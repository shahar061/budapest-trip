"use client";

import { useRef, useState } from "react";
import { PLACE_CATEGORIES, VIDEO_STATUSES, type VideoCandidate, type VideoImport } from "@trip/core";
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
      : VIDEO_STATUSES[video.status];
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

/** Link field + upload button. Calls onStarted with the new import's id. */
export function ImportForm({ onStarted, initialUrl = "", compact = false }: {
  onStarted?: (id: string) => void;
  initialUrl?: string;
  compact?: boolean;
}) {
  const { importLink, importFile } = useVideos();
  const [url, setUrl] = useState(initialUrl);
  const [pending, setPending] = useState<"link" | "file" | null>(null);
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
        <label htmlFor="video-url" className="text-sm font-medium">הדביקו קישור לטיקטוק או לרילס</label>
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
      <input ref={fileRef} type="file" accept="video/*" className="sr-only" tabIndex={-1} aria-hidden="true" onChange={pick} />
      {!compact && <p className="text-xs text-muted">הקישור לא עובד? שמרו את הסרטון והעלו אותו כקובץ (עד 50MB).</p>}
      <button type="button" disabled={pending !== null} onClick={() => fileRef.current?.click()}
        className="btn btn-soft h-11 px-3 text-sm text-teal-ink">
        {pending === "file" ? "מעלה…" : "העלאת קובץ וידאו במקום קישור"}
      </button>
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
