import type { SupabaseClient } from "@supabase/supabase-js";
import { detectVideoPlatform, isTextImport, type VideoExtraction, type VideoPlatform, type VideoStatus } from "@trip/core";
import type { Locale } from "@/i18n/locales";
import type { PlaceMatcher } from "@/lib/places/matcher";
import { HereMatcher, claimAsService } from "@/lib/places/here-search";
import type { ImportCost } from "./cost";
import { DownloadError, MAX_VIDEO_BYTES, downloadFromLink, fetchCaption, fetchCaptionOnly, type DownloadedVideo } from "./download";
import { ArticleError, readArticle } from "./article";
import { IMPORT_PROBLEMS } from "./problems";
import { extractFromText, extractFromVideo } from "./extract";

export const VIDEO_BUCKET = "videos";

/** Videos name a handful of places; listicles ("30 best ruin bars") name many more. */
const MAX_PLACES_VIDEO = 15;
const MAX_PLACES_TEXT = 30;

type ImportRow = {
  id: string;
  trip_id: string;
  url: string | null;
  platform: VideoPlatform | null;
  storage_path: string | null;
  transcript: string | null;
};

type ImportOptions = {
  /** Off: TikTok and Instagram links are read from the caption, and no video is fetched. */
  videoDownload: boolean;
  /** Filled with what the run spends, failed runs too. */
  cost: ImportCost;
  /** The language of whoever started the import: what the model writes is in it. */
  locale: Locale;
  matcher?: PlaceMatcher;
};

/**
 * Runs one import end to end: download (or read the upload), send to the model, match places on
 * the map, store the result. Status changes reach the browser through Realtime. Uses the service
 * role client: the caller must already have checked that the user belongs to the import's trip.
 * Never throws; failures end in status "failed" with a Hebrew message. Answers whether the import
 * ended up ready.
 */
export async function runVideoImport(
  admin: SupabaseClient,
  videoId: string,
  options: ImportOptions,
): Promise<boolean> {
  let ready = false;
  await runPipeline(admin, videoId, options, (status) => (ready = status === "ready"));
  return ready;
}

async function runPipeline(
  admin: SupabaseClient,
  videoId: string,
  { videoDownload, cost, locale, matcher: matcherOverride }: ImportOptions,
  onStatus: (status: VideoStatus) => void,
): Promise<void> {
  const log = { videoId } as Record<string, unknown>;
  const setStatus: SetStatus = async (status, extra = {}) => {
    onStatus(status);
    const { error } = await admin
      .from("video_imports")
      .update({ status, updated_at: new Date().toISOString(), ...extra })
      .eq("id", videoId);
    if (error) console.error("video status update failed", { ...log, status, error: error.message });
  };

  const { data: row, error: loadError } = await admin
    .from("video_imports")
    .select("id, trip_id, url, platform, storage_path, transcript")
    .eq("id", videoId)
    .single<ImportRow>();
  if (loadError || !row) {
    console.error("video import not found", { ...log, error: loadError?.message });
    return;
  }
  log.tripId = row.trip_id;
  log.platform = row.platform;

  // Members can edit their import rows directly, and this runs with the service role: never touch
  // another trip's file, and never fetch a link that isn't on the platform it claims.
  const foreignFile = row.storage_path && (!row.storage_path.startsWith(`${row.trip_id}/`) || row.storage_path.includes(".."));
  const wrongLink = (row.platform === "tiktok" || row.platform === "instagram") && row.url && detectVideoPlatform(row.url) !== row.platform;
  if (foreignFile || wrongLink) {
    console.warn("video import refused", { ...log, foreignFile: !!foreignFile, wrongLink: !!wrongLink });
    await setStatus("failed", { error: IMPORT_PROBLEMS.download });
    return;
  }

  const { data: trip, error: tripError } = await admin
    .from("trips")
    .select("destination, lat, lng, bbox, stops")
    .eq("id", row.trip_id)
    .single<{
      destination: string;
      lat: number;
      lng: number;
      bbox: number[] | null;
      stops: { destination: string; lat: number; lng: number; bbox: number[] | null }[] | null;
    }>();
  if (tripError || !trip) {
    console.error("video import trip not found", { ...log, error: tripError?.message });
    await setStatus("failed", { error: IMPORT_PROBLEMS.extract });
    return;
  }
  const stops = trip.stops?.length ? trip.stops : [{ destination: trip.destination, lat: trip.lat, lng: trip.lng, bbox: trip.bbox }];
  const matcher =
    matcherOverride ??
    new HereMatcher({ apiKey: process.env.HERE_API_KEY, stops, claim: (service) => claimAsService(admin, service) });

  if (isTextImport(row.platform)) {
    await runTextImport(admin, row, trip.destination, locale, matcher, cost, setStatus, log);
    return;
  }

  try {
    await setStatus("downloading", { error: null });
    let video: DownloadedVideo | { bytes: null; mimeType: string; caption: string };
    let note: string | null = null;
    const socialLink = !row.storage_path && row.url && (row.platform === "tiktok" || row.platform === "instagram");
    if (socialLink && !videoDownload) {
      const caption = await fetchCaptionOnly(row.url!, row.platform as "tiktok" | "instagram", cost);
      if (!caption) {
        await setStatus("failed", { error: IMPORT_PROBLEMS.noCaption });
        return;
      }
      log.captionChars = caption.length;
      video = { bytes: null, mimeType: "video/mp4", caption };
      note = IMPORT_PROBLEMS.captionByChoice;
    } else {
      try {
        video = await loadVideo(admin, row, cost);
        log.bytes = video.bytes.byteLength;
      } catch (e) {
        const message = e instanceof Error ? e.message : String(e);
        console.warn("video download failed", { ...log, error: message });
        const tooLarge = /too large/.test(message);
        // A link whose video we can't get may still name its places in the caption.
        const caption =
          !tooLarge && row.url && (row.platform === "tiktok" || row.platform === "instagram")
            ? await fetchCaption(row.url, row.platform)
            : null;
        if (!caption) {
          await setStatus("failed", { error: tooLarge ? IMPORT_PROBLEMS.tooLarge : IMPORT_PROBLEMS.download });
          return;
        }
        console.info("video import falling back to caption", { ...log, captionChars: caption.length });
        video = { bytes: null, mimeType: "video/mp4", caption };
        note = IMPORT_PROBLEMS.captionOnly;
      }
    }

    await setStatus("transcribing");
    let extraction;
    try {
      extraction = await extractFromVideo({ ...video, destination: trip.destination, locale, cost, logContext: log });
    } catch (e) {
      console.error("video extraction failed", { ...log, error: e instanceof Error ? e.message : String(e) });
      await setStatus("failed", { error: IMPORT_PROBLEMS.extract });
      return;
    }

    await saveExtraction(admin, row, extraction, extraction.transcript, MAX_PLACES_VIDEO, matcher, setStatus, log);
    await setStatus("ready", { error: note });
  } catch (e) {
    console.error("video import crashed", { ...log, error: e instanceof Error ? e.message : String(e) });
    await setStatus("failed", { error: IMPORT_PROBLEMS.extract });
  } finally {
    // Uploaded files are only needed for this one run.
    if (row.storage_path) {
      const { error } = await admin.storage.from(VIDEO_BUCKET).remove([row.storage_path]);
      if (error) console.error("video file delete failed", { ...log, error: error.message });
      else await admin.from("video_imports").update({ storage_path: null }).eq("id", videoId);
    }
  }
}

type SetStatus = (status: VideoStatus, extra?: Record<string, unknown>) => Promise<void>;

/** An article link (fetched and read here) or pasted text (already in `transcript`). */
async function runTextImport(
  admin: SupabaseClient,
  row: ImportRow,
  destination: string,
  locale: Locale,
  matcher: PlaceMatcher,
  cost: ImportCost,
  setStatus: SetStatus,
  log: Record<string, unknown>,
): Promise<void> {
  try {
    await setStatus("downloading", { error: null });
    let text: string;
    let title: string | null = null;
    if (row.platform === "article") {
      if (!row.url) throw new Error("article without url");
      try {
        const article = await readArticle(row.url);
        text = article.text;
        title = article.title;
        log.siteName = article.siteName;
      } catch (e) {
        const kind = e instanceof ArticleError ? e.kind : "unreachable";
        console.warn("article read failed", { ...log, kind, error: e instanceof Error ? e.message : String(e) });
        const error = kind === "unreadable" ? IMPORT_PROBLEMS.articleUnreadable : kind === "not_html" ? IMPORT_PROBLEMS.articleNotHtml : IMPORT_PROBLEMS.articleUnreachable;
        await setStatus("failed", { error });
        return;
      }
    } else {
      text = row.transcript ?? "";
      if (!text.trim()) throw new Error("pasted text is empty");
    }
    log.chars = text.length;

    await setStatus("transcribing", { transcript: text });
    let extraction;
    try {
      extraction = await extractFromText({ text, title, url: row.url, destination, locale, cost, logContext: log });
    } catch (e) {
      console.error("text extraction failed", { ...log, error: e instanceof Error ? e.message : String(e) });
      await setStatus("failed", { error: IMPORT_PROBLEMS.extractText });
      return;
    }

    await saveExtraction(admin, row, extraction, text, MAX_PLACES_TEXT, matcher, setStatus, log);
    await setStatus("ready", { error: null });
  } catch (e) {
    console.error("text import crashed", { ...log, error: e instanceof Error ? e.message : String(e) });
    await setStatus("failed", { error: IMPORT_PROBLEMS.extractText });
  }
}

/** Stores the model's answer and matches each place on the map, one insert at a time. */
async function saveExtraction(
  admin: SupabaseClient,
  row: ImportRow,
  extraction: VideoExtraction,
  transcript: string,
  maxPlaces: number,
  matcher: PlaceMatcher,
  setStatus: SetStatus,
  log: Record<string, unknown>,
): Promise<void> {
  await setStatus("extracting", {
    title: extraction.title,
    language: extraction.language,
    transcript,
    summary: extraction.summary,
    tips: extraction.tips,
  });

  // Retries start clean.
  await admin.from("video_place_candidates").delete().eq("video_id", row.id);
  const seen = new Set<string>();
  for (const p of extraction.places.slice(0, maxPlaces)) {
    const key = p.name.trim().toLowerCase();
    if (!key || seen.has(key)) continue;
    seen.add(key);
    let match = null;
    try {
      match = await matcher.match({ name: p.name, areaHint: p.area_hint, category: p.category });
    } catch (e) {
      console.warn("place match failed", { ...log, name: p.name, error: e instanceof Error ? e.message : String(e) });
    }
    // One insert per place, so the list fills in live while the rest are still being matched.
    const { error } = await admin.from("video_place_candidates").insert({
      video_id: row.id,
      trip_id: row.trip_id,
      name: p.name,
      category: p.category,
      quote: p.quote,
      area_hint: p.area_hint ?? null,
      matched_name: match?.name ?? null,
      address: match?.address ?? null,
      lat: match?.lat ?? null,
      lng: match?.lng ?? null,
      match_ref: match?.ref ?? null,
    });
    if (error) console.error("candidate insert failed", { ...log, error: error.message });
  }
  console.info("import ready", { ...log, places: seen.size });
}

async function loadVideo(admin: SupabaseClient, row: ImportRow, cost: ImportCost): Promise<DownloadedVideo> {
  if (row.storage_path) {
    const { data, error } = await admin.storage.from(VIDEO_BUCKET).download(row.storage_path);
    if (error || !data) throw new DownloadError(`storage download: ${error?.message ?? "no data"}`);
    if (data.size > MAX_VIDEO_BYTES) throw new DownloadError(`video too large: ${data.size} bytes`);
    // iPhones record QuickTime; Gemini names that type "video/mov".
    const mimeType = !data.type || data.type === "application/octet-stream" ? "video/mp4" : data.type.replace("video/quicktime", "video/mov");
    return { bytes: new Uint8Array(await data.arrayBuffer()), mimeType, caption: null };
  }
  if (row.url && (row.platform === "tiktok" || row.platform === "instagram")) {
    return downloadFromLink(row.url, row.platform, cost);
  }
  throw new DownloadError("nothing to download");
}
