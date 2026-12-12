"use client";

import { useRef, useState } from "react";
import { PASTED_TEXT_MAX, PASTED_TEXT_MIN, PLACE_CATEGORIES, VIDEO_PLATFORMS, importStatusLabel, isTextImport, type VideoCandidate, type VideoImport } from "@trip/core";
import { CATEGORY_TINT } from "@/components/place-card";
import { useVideos } from "@/lib/videos/store";

const STATUS_TINT: Record<string, string> = {
  ready: "bg-teal-tint text-teal-ink",
  failed: "bg-[#FDECE4] text-[#8F3414]",
  working: "bg-sun-tint text-sun-ink",
};

/** Status chip; a stuck import shows as failed. */
export function StatusChip({ video, count }: { video: VideoImport; count?: number }) {
  const { isStuck } = useVideos();
  const failed = video.status === "failed" || isStuck(video);
  const tint = failed ? STATUS_TINT.failed : video.status === "ready" ? STATUS_TINT.ready : STATUS_TINT.working;
  const text = failed
    ? "נכשל"
    : video.status === "ready" && count !== undefined
      ? `מוכן · ${count === 1 ? "מקום אחד" : `${count} מקומות`}`
      : importStatusLabel(video.status, video.platform);
  return (
    <span role="status" className={`w-fit rounded-full px-2 py-0.5 text-[11px] font-medium ${tint}`}>
      {text}
    </span>
  );
}

/** A finished import's caveat, e.g. places found from the caption only because the video wouldn't download. */
export function readyNote(video: VideoImport): string | null {
  return video.status === "ready" ? video.error : null;
}

/** Soft notice for `readyNote`. */
export function ReadyNote({ text }: { text: string }) {
  return (
    <p role="note" className="rounded-2xl border border-line bg-sun-tint p-3 text-sm text-sun-ink">
      {text}
    </p>
  );
}

/** The error text for a failed or stuck import. */
export function failureText(video: VideoImport, stuck: boolean): string | null {
  if (stuck) return "העיבוד נתקע באמצע. נסו שוב.";
  return video.status === "failed" ? video.error ?? "משהו השתבש." : null;
}

/** "www.timeout.com/…" → "timeout.com". */
export function siteOf(url: string | null): string | null {
  if (!url) return null;
  try {
    return new URL(url).hostname.replace(/^www\./, "");
  } catch {
    return null;
  }
}

/** Short label for the import list and detail header: "TikTok", "כתבה · timeout.com", "טקסט שהודבק". */
export function kindLabel(video: VideoImport): string {
  const platform = video.platform ?? "other";
  const site = platform === "article" || (platform === "text" && video.url) ? siteOf(video.url) : null;
  return site ? `${VIDEO_PLATFORMS[platform === "text" ? "article" : platform]} · ${site}` : VIDEO_PLATFORMS[platform];
}

const ICON_PATHS = {
  video: "M3 5h13v14H3zM16 10l5-3v10l-5-3z",
  text: "M7 3h7l5 5v13H7zM14 3v5h5M10 13h6M10 17h4",
};

/** Small video / document icon for an import's kind. */
export function KindIcon({ video, className = "" }: { video: VideoImport; className?: string }) {
  return (
    <svg aria-hidden="true" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8"
      strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d={isTextImport(video.platform) ? ICON_PATHS.text : ICON_PATHS.video} />
    </svg>
  );
}

/** A failed article: the page couldn't be read, so the user pastes its text instead. */
export function needsPastedText(video: VideoImport, stuck: boolean): boolean {
  return video.platform === "article" && video.status === "failed" && !stuck;
}

/**
 * Text box for pasting an article, a message or an email. With `replaceId` the text replaces
 * the article import that couldn't be read, so it keeps its link and place in the list.
 */
export function PasteTextBox({ replaceId, onStarted, onCancel, autoFocus = false }: {
  replaceId?: string;
  onStarted?: (id: string) => void;
  onCancel?: () => void;
  autoFocus?: boolean;
}) {
  const { importText } = useVideos();
  const [text, setText] = useState("");
  const [pending, setPending] = useState(false);
  const length = text.trim().length;
  const fieldId = replaceId ? `paste-${replaceId}` : "paste-text";

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    if (length < PASTED_TEXT_MIN) return;
    setPending(true);
    const id = await importText(text.trim().slice(0, PASTED_TEXT_MAX), replaceId);
    setPending(false);
    if (id) {
      setText("");
      onStarted?.(id);
    }
  }

  return (
    <form onSubmit={submit} className="flex flex-col gap-2">
      <label htmlFor={fieldId} className="text-sm font-medium">
        {replaceId ? "הדבקת הטקסט של הכתבה" : "הדביקו טקסט: כתבה, הודעה או מייל עם המלצות"}
      </label>
      <textarea id={fieldId} dir="auto" value={text} onChange={(e) => setText(e.target.value)} autoFocus={autoFocus}
        rows={7} maxLength={PASTED_TEXT_MAX + 2000}
        className="min-h-40 resize-y rounded-xl border border-line bg-surface p-3 text-sm leading-relaxed" />
      <div className="flex flex-wrap items-center justify-between gap-2">
        <span className="text-xs text-muted">
          {length < PASTED_TEXT_MIN
            ? `לפחות ${PASTED_TEXT_MIN} תווים`
            : `${length.toLocaleString("he-IL")} תווים${length > PASTED_TEXT_MAX ? ` · רק ${PASTED_TEXT_MAX.toLocaleString("he-IL")} הראשונים ינותחו` : ""}`}
        </span>
        <div className="flex gap-2">
          {onCancel && <button type="button" onClick={onCancel} className="btn btn-soft h-11 px-4 text-sm">ביטול</button>}
          <button type="submit" disabled={pending || length < PASTED_TEXT_MIN} className="btn btn-primary h-11 px-4 text-sm">
            {pending ? "שולח…" : "ניתוח הטקסט"}
          </button>
        </div>
      </div>
    </form>
  );
}

/** Link field + upload and paste buttons. Calls onStarted with the new import's id. */
export function ImportForm({ onStarted, initialUrl = "", compact = false }: {
  onStarted?: (id: string) => void;
  initialUrl?: string;
  compact?: boolean;
}) {
  const { importLink, importFile } = useVideos();
  const [url, setUrl] = useState(initialUrl);
  const [pending, setPending] = useState<"link" | "file" | null>(null);
  const [pasting, setPasting] = useState(false);
  const fileRef = useRef<HTMLInputElement>(null);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    if (!url.trim()) return;
    setPending("link");
    const id = await importLink(url.trim());
    setPending(null);
    if (id) {
      setUrl("");
      onStarted?.(id);
    }
  }

  async function pick(e: React.ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    e.target.value = "";
    if (!file) return;
    setPending("file");
    const id = await importFile(file);
    setPending(null);
    if (id) onStarted?.(id);
  }

  return (
    <div className="flex flex-col gap-2">
      <form onSubmit={submit} className="flex flex-col gap-1.5">
        <label htmlFor="video-url" className="text-sm font-medium">הדביקו קישור לסרטון או לכתבה</label>
        <div className="flex gap-2">
          <input id="video-url" type="url" dir="ltr" inputMode="url" placeholder="https://" value={url}
            onChange={(e) => setUrl(e.target.value)} required
            className="h-11 min-w-0 flex-1 rounded-xl border border-line bg-surface px-3 text-sm" />
          <button type="submit" disabled={pending !== null}
            className="btn btn-primary h-11 shrink-0 px-4 text-sm">
            {pending === "link" ? "שולח…" : "ייבוא"}
          </button>
        </div>
      </form>
      <p className="text-xs text-muted">TikTok, Reels, או כל כתבה ובלוג על הטיול.</p>
      <input ref={fileRef} type="file" accept="video/*" className="sr-only" tabIndex={-1} aria-hidden="true" onChange={pick} />
      {pasting ? (
        <PasteTextBox autoFocus onCancel={() => setPasting(false)} onStarted={(id) => { setPasting(false); onStarted?.(id); }} />
      ) : (
        <>
          {!compact && <p className="text-xs text-muted">סרטון שהקישור שלו לא עובד? שמרו אותו והעלו כקובץ (עד 50MB).</p>}
          <div className="grid grid-cols-2 gap-2">
            <button type="button" disabled={pending !== null} onClick={() => fileRef.current?.click()}
              className="btn btn-soft h-11 px-3 text-sm text-teal-ink">
              {pending === "file" ? "מעלה…" : "העלאת סרטון"}
            </button>
            <button type="button" disabled={pending !== null} onClick={() => setPasting(true)}
              className="btn btn-soft h-11 px-3 text-sm text-teal-ink">
              הדבקת טקסט
            </button>
          </div>
        </>
      )}
    </div>
  );
}

/** One candidate place: name, category, quote, and whether the map found it. */
export function CandidateInfo({ c }: { c: VideoCandidate }) {
  const found = c.lat !== null && c.lng !== null;
  return (
    <span className="flex min-w-0 flex-1 flex-col gap-1">
      <span className="flex flex-wrap items-center gap-1.5">
        <span className="font-display text-[15px] font-bold">{c.matched_name ?? c.name}</span>
        <span className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${CATEGORY_TINT[c.category]}`}>
          {PLACE_CATEGORIES[c.category]}
        </span>
      </span>
      {c.quote && <span className="text-[13px] text-ink/80">״{c.quote}״</span>}
      <span className={`text-xs ${found ? "text-teal-ink" : "text-[#8F3414]"}`}>
        {found ? `אומת במפה${c.address ? ` · ${c.address}` : ""}` : "לא נמצא במפה · בדקו ידנית"}
      </span>
      {c.status === "accepted" && <span className="text-xs font-medium text-muted">נוסף למאגר</span>}
    </span>
  );
}
