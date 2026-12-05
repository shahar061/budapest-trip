/**
 * Fetches a public TikTok or Instagram video the way a browser would: load the post page, read the
 * video address from the data the page embeds, then download it with the cookies that page set.
 * No binaries, so it runs inside a plain Vercel Function. Best effort: platforms change their pages
 * and sometimes answer with a bot check. Either way the import fails with a message asking for a
 * file upload, which always works.
 */

export type DownloadedVideo = { bytes: Uint8Array; mimeType: string; caption: string | null };

export class DownloadError extends Error {}

/** Bigger files are refused; the model gets the video inline, base64-encoded. */
export const MAX_VIDEO_BYTES = 45 * 1024 * 1024;

const BROWSER_HEADERS = {
  "User-Agent":
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
  "Accept-Language": "en-US,en;q=0.9",
  Accept: "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
};

const TIMEOUT_MS = 30_000;

function cookieHeader(res: Response): string {
  return res.headers
    .getSetCookie()
    .map((c) => c.split(";")[0])
    .join("; ");
}

/** Reads a response body, giving up past MAX_VIDEO_BYTES. */
async function readCapped(res: Response): Promise<Uint8Array> {
  const declared = Number(res.headers.get("content-length") ?? 0);
  if (declared > MAX_VIDEO_BYTES) throw new DownloadError(`video too large: ${declared} bytes`);
  if (!res.body) throw new DownloadError("empty video response");
  const chunks: Uint8Array[] = [];
  let total = 0;
  const reader = res.body.getReader();
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    total += value.byteLength;
    if (total > MAX_VIDEO_BYTES) {
      await reader.cancel();
      throw new DownloadError(`video too large: over ${MAX_VIDEO_BYTES} bytes`);
    }
    chunks.push(value);
  }
  const out = new Uint8Array(total);
  let at = 0;
  for (const c of chunks) {
    out.set(c, at);
    at += c.byteLength;
  }
  return out;
}

async function fetchVideo(url: string, headers: Record<string, string>): Promise<Uint8Array> {
  const res = await fetch(url, { headers: { ...BROWSER_HEADERS, ...headers }, signal: AbortSignal.timeout(TIMEOUT_MS * 2) });
  if (!res.ok) throw new DownloadError(`video fetch failed: HTTP ${res.status}`);
  return readCapped(res);
}

// TikTok ---------------------------------------------------------------------

type TikTokBitrate = { Bitrate?: number; PlayAddr?: { UrlList?: string[] } };
type TikTokItem = {
  desc?: string;
  video?: { playAddr?: string; downloadAddr?: string; bitrateInfo?: TikTokBitrate[] };
};

async function downloadTikTok(url: string): Promise<DownloadedVideo> {
  // Short links (vm.tiktok.com) redirect to the full post page.
  const page = await fetch(url, { headers: BROWSER_HEADERS, redirect: "follow", signal: AbortSignal.timeout(TIMEOUT_MS) });
  if (!page.ok) throw new DownloadError(`tiktok page: HTTP ${page.status}`);
  const html = await page.text();
  // TikTok's bot check ("Please wait…" proof-of-work page). We don't try to solve it: the user
  // gets the upload fallback instead.
  if (html.includes("_wafchallengeid")) throw new DownloadError("tiktok page: bot challenge served");
  const m = html.match(/<script id="__UNIVERSAL_DATA_FOR_REHYDRATION__"[^>]*>([\s\S]*?)<\/script>/);
  if (!m) throw new DownloadError("tiktok page: no embedded data (blocked or changed)");

  let item: TikTokItem | undefined;
  try {
    const data = JSON.parse(m[1]);
    const detail = data?.__DEFAULT_SCOPE__?.["webapp.video-detail"];
    if (detail?.statusCode && detail.statusCode !== 0) {
      throw new DownloadError(`tiktok video unavailable: status ${detail.statusCode}`);
    }
    item = detail?.itemInfo?.itemStruct;
  } catch (e) {
    if (e instanceof DownloadError) throw e;
    throw new DownloadError("tiktok page: embedded data is not JSON");
  }

  // The lowest bitrate is plenty: the model samples about one frame a second.
  const variants = (item?.video?.bitrateInfo ?? [])
    .filter((b) => b.PlayAddr?.UrlList?.[0])
    .sort((a, b) => (a.Bitrate ?? 0) - (b.Bitrate ?? 0));
  const videoUrl = variants[0]?.PlayAddr?.UrlList?.[0] ?? item?.video?.playAddr ?? item?.video?.downloadAddr;
  if (!videoUrl) throw new DownloadError("tiktok page: no video address (photo post or private?)");

  const bytes = await fetchVideo(videoUrl, { Cookie: cookieHeader(page), Referer: "https://www.tiktok.com/" });
  return { bytes, mimeType: "video/mp4", caption: item?.desc?.trim() || null };
}

// Instagram ------------------------------------------------------------------

const IG_APP_ID = "936619743392459"; // Instagram web app's public id, sent by every browser.

function instagramShortcode(url: string): string {
  const m = new URL(url).pathname.match(/\/(?:reels?|p|tv)\/([A-Za-z0-9_-]+)/);
  if (!m) throw new DownloadError("instagram: no post code in link");
  return m[1];
}

function unescapeJsonString(s: string): string {
  try {
    return JSON.parse(`"${s}"`);
  } catch {
    return s;
  }
}

async function downloadInstagram(url: string): Promise<DownloadedVideo> {
  const code = instagramShortcode(url);

  // 1) The public embed page sometimes carries the video address.
  const embed = await fetch(`https://www.instagram.com/p/${code}/embed/captioned/`, {
    headers: BROWSER_HEADERS,
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  let videoUrl: string | null = null;
  let caption: string | null = null;
  if (embed.ok) {
    const html = await embed.text();
    const v = html.match(/\\?"video_url\\?"\s*:\s*\\?"((?:[^"\\]|\\.)+?)\\?"/);
    if (v) videoUrl = unescapeJsonString(v[1].replace(/\\\\/g, "\\")).replace(/\\\//g, "/");
    const c = html.match(/<div class="Caption"[^>]*>([\s\S]*?)<\/div>/);
    if (c) caption = c[1].replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim() || null;
  }

  // 2) The web app's public GraphQL query, as a logged-out browser makes it.
  if (!videoUrl) {
    const q = new URL("https://www.instagram.com/graphql/query/");
    q.searchParams.set("doc_id", "8845758582119845");
    q.searchParams.set("variables", JSON.stringify({ shortcode: code }));
    const res = await fetch(q, {
      headers: { ...BROWSER_HEADERS, "X-IG-App-ID": IG_APP_ID, Referer: `https://www.instagram.com/reel/${code}/` },
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (res.ok) {
      const data = await res.json().catch(() => null);
      const media = data?.data?.xdt_shortcode_media;
      videoUrl = media?.video_url ?? null;
      caption ??= media?.edge_media_to_caption?.edges?.[0]?.node?.text ?? null;
    }
  }

  if (!videoUrl) throw new DownloadError("instagram: video address not available without login");
  const bytes = await fetchVideo(videoUrl, { Referer: "https://www.instagram.com/" });
  return { bytes, mimeType: "video/mp4", caption };
}

export async function downloadFromLink(url: string, platform: "tiktok" | "instagram"): Promise<DownloadedVideo> {
  return platform === "tiktok" ? downloadTikTok(url) : downloadInstagram(url);
}
