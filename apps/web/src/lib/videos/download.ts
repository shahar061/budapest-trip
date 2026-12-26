/**
 * Fetches a public TikTok or Instagram video. No binaries, so it runs inside a plain Vercel Function.
 *
 * Since late 2026 both platforms refuse logged-out server fetches: TikTok's post page answers with a
 * bot-check page and Instagram's media query requires a login. So TikTok goes through tikwm.com, a
 * free public download service, first, and the old page read stays as a second try. Instagram goes
 * through Apify's Instagram scraper when APIFY_TOKEN is set (about $2.70 per 1,000 posts; Apify's
 * free plan includes $5 a month), then the embed page and GraphQL tries, which rarely work now.
 * When no video comes back, the pipeline falls back to the post's caption (`fetchCaption`) and asks
 * for a file upload.
 */

import { APIFY_POST_USD, type ImportCost } from "./cost";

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

type TikwmResponse = {
  code?: number;
  msg?: string;
  data?: { title?: string; play?: string; wmplay?: string; size?: number; images?: string[] };
};

/** Asks tikwm.com for the post. Its links are absolute, or relative to tikwm.com. */
async function tikwm(url: string): Promise<{ videoUrl: string | null; caption: string | null }> {
  const api = new URL("https://www.tikwm.com/api/");
  api.searchParams.set("url", url);
  api.searchParams.set("hd", "0");
  const res = await fetch(api, { headers: { "User-Agent": BROWSER_HEADERS["User-Agent"] }, signal: AbortSignal.timeout(TIMEOUT_MS) });
  if (!res.ok) throw new DownloadError(`tikwm: HTTP ${res.status}`);
  const body = (await res.json().catch(() => null)) as TikwmResponse | null;
  if (!body || body.code !== 0 || !body.data) throw new DownloadError(`tikwm: ${body?.msg ?? "bad response"}`);
  const play = body.data.play || body.data.wmplay || null;
  return {
    videoUrl: play ? new URL(play, "https://www.tikwm.com").toString() : null,
    caption: body.data.title?.trim() || null,
  };
}

async function downloadTikTok(url: string): Promise<DownloadedVideo> {
  let tikwmError: unknown;
  try {
    const { videoUrl, caption } = await tikwm(url);
    if (!videoUrl) throw new DownloadError("tikwm: no video (photo post?)");
    return { bytes: await fetchVideo(videoUrl, {}), mimeType: "video/mp4", caption };
  } catch (e) {
    if (e instanceof DownloadError && /too large/.test(e.message)) throw e;
    tikwmError = e;
  }
  try {
    return await downloadTikTokPage(url);
  } catch (e) {
    const first = tikwmError instanceof Error ? tikwmError.message : String(tikwmError);
    throw new DownloadError(`${first}; ${e instanceof Error ? e.message : String(e)}`);
  }
}

async function downloadTikTokPage(url: string): Promise<DownloadedVideo> {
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

/** The public embed page: sometimes the video address, usually the caption. */
async function instagramEmbed(code: string): Promise<{ videoUrl: string | null; caption: string | null }> {
  const embed = await fetch(`https://www.instagram.com/p/${code}/embed/captioned/`, {
    headers: BROWSER_HEADERS,
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  if (!embed.ok) return { videoUrl: null, caption: null };
  const html = await embed.text();
  let videoUrl: string | null = null;
  let caption: string | null = null;
  const v = html.match(/\\?"video_url\\?"\s*:\s*\\?"((?:[^"\\]|\\.)+?)\\?"/);
  if (v) videoUrl = unescapeJsonString(v[1].replace(/\\\\/g, "\\")).replace(/\\\//g, "/");
  const c = html.match(/<div class="Caption"[^>]*>([\s\S]*?)<\/div>/);
  if (c) caption = decodeEntities(c[1].replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]+>/g, " ")).replace(/[ \t]+/g, " ").trim() || null;
  return { videoUrl, caption };
}

function decodeEntities(s: string): string {
  return s
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Number(n)))
    .replace(/&#x([0-9a-f]+);/gi, (_, n) => String.fromCodePoint(parseInt(n, 16)))
    .replace(/&quot;/g, '"')
    .replace(/&#039;|&apos;/g, "'")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&amp;/g, "&");
}

type ApifyPost = { type?: string; videoUrl?: string; caption?: string };

/**
 * Apify's own Instagram scraper (apify/instagram-scraper), run synchronously for one post. Null
 * when APIFY_TOKEN isn't set.
 */
async function apifyInstagram(code: string, cost: ImportCost): Promise<{ videoUrl: string | null; caption: string | null } | null> {
  const token = process.env.APIFY_TOKEN;
  if (!token) return null;
  const paid = cost.start(APIFY_POST_USD);
  const res = await fetch("https://api.apify.com/v2/acts/apify~instagram-scraper/run-sync-get-dataset-items?timeout=120", {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      directUrls: [`https://www.instagram.com/p/${code}/`],
      resultsType: "details",
      resultsLimit: 1,
      addParentData: false,
    }),
    signal: AbortSignal.timeout(150_000),
  });
  if (!res.ok) {
    paid.settle(0);
    const text = await res.text().catch(() => "");
    throw new DownloadError(`apify: HTTP ${res.status} ${text.slice(0, 200)}`);
  }
  const items = (await res.json().catch(() => null)) as ApifyPost[] | null;
  const post = Array.isArray(items) ? items[0] : undefined;
  return { videoUrl: post?.videoUrl || null, caption: post?.caption?.trim() || null };
}

async function downloadInstagram(url: string, cost: ImportCost): Promise<DownloadedVideo> {
  const code = instagramShortcode(url);
  let videoUrl: string | null = null;
  let caption: string | null = null;
  let apifyError: string | null = null;

  // 1) Apify, when configured. The only route that reliably works without a login.
  try {
    const r = await apifyInstagram(code, cost);
    if (r) ({ videoUrl, caption } = r);
  } catch (e) {
    apifyError = e instanceof Error ? e.message : String(e);
    console.warn("apify instagram failed", { code, error: apifyError });
  }
  if (videoUrl) {
    const bytes = await fetchVideo(videoUrl, { Referer: "https://www.instagram.com/" });
    return { bytes, mimeType: "video/mp4", caption };
  }

  // 2) The public embed page sometimes carries the video address.
  const embed = await instagramEmbed(code);
  videoUrl = embed.videoUrl;
  caption ??= embed.caption;

  // 3) The web app's public GraphQL query, as a logged-out browser makes it.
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

  if (!videoUrl) {
    const why = process.env.APIFY_TOKEN ? (apifyError ?? "apify: no video in result (photo post?)") : "APIFY_TOKEN not set";
    throw new DownloadError(`instagram: video address not available without login (${why})`);
  }
  const bytes = await fetchVideo(videoUrl, { Referer: "https://www.instagram.com/" });
  return { bytes, mimeType: "video/mp4", caption };
}

/**
 * The post's caption only, for when the video itself can't be fetched. Never throws: null when
 * nothing came back.
 */
export async function fetchCaption(url: string, platform: "tiktok" | "instagram"): Promise<string | null> {
  try {
    if (platform === "instagram") return (await instagramEmbed(instagramShortcode(url))).caption;
    const fromTikwm = await tikwm(url).then((r) => r.caption, () => null);
    if (fromTikwm) return fromTikwm;
    return await tiktokOembed(url);
  } catch {
    return null;
  }
}

/** TikTok's official oEmbed endpoint; its "title" is the caption. */
async function tiktokOembed(url: string): Promise<string | null> {
  const o = new URL("https://www.tiktok.com/oembed");
  o.searchParams.set("url", url);
  const res = await fetch(o, { headers: BROWSER_HEADERS, signal: AbortSignal.timeout(TIMEOUT_MS) });
  if (!res.ok) return null;
  const body = (await res.json().catch(() => null)) as { title?: string } | null;
  return body?.title?.trim() || null;
}

/** The full post address behind a share link (vt.tiktok.com/…), or the link itself. */
async function expandTikTokLink(url: string): Promise<string> {
  if (/\/video\/\d+/.test(url)) return url;
  const res = await fetch(url, { headers: BROWSER_HEADERS, redirect: "manual", signal: AbortSignal.timeout(TIMEOUT_MS) });
  await res.body?.cancel();
  const next = res.headers.get("location");
  return next ? new URL(next, url).toString() : url;
}

/**
 * The post's caption when video downloads are switched off. Never asks for the video, and stays
 * away from tikwm.com: TikTok's own oEmbed, or Instagram's public embed page and then Apify's
 * record of the post. Never throws: null when nothing came back.
 */
export async function fetchCaptionOnly(url: string, platform: "tiktok" | "instagram", cost: ImportCost): Promise<string | null> {
  try {
    if (platform === "tiktok") return await tiktokOembed(await expandTikTokLink(url));
    const code = instagramShortcode(url);
    const embed = await instagramEmbed(code).catch(() => null);
    return embed?.caption ?? (await apifyInstagram(code, cost))?.caption ?? null;
  } catch (e) {
    console.warn("caption fetch failed", { platform, error: e instanceof Error ? e.message : String(e) });
    return null;
  }
}

export async function downloadFromLink(url: string, platform: "tiktok" | "instagram", cost: ImportCost): Promise<DownloadedVideo> {
  return platform === "tiktok" ? downloadTikTok(url) : downloadInstagram(url, cost);
}
