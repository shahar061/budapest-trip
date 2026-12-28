"use client";

import { useLocale, useTranslations } from "next-intl";
import { useRef, useState } from "react";
import { PASTED_TEXT_MAX, PASTED_TEXT_MIN, VIDEO_PLATFORMS, isTextImport, type VideoCandidate, type VideoImport } from "@trip/core";
import { CATEGORY_TINT } from "@/components/place-card";
import { problemOf } from "@/lib/videos/problems";
import { useVideos } from "@/lib/videos/store";

const STATUS_TINT: Record<string, string> = {
  ready: "bg-accent-tint text-accent-ink",
  failed: "bg-[#FDECE4] text-[#8F3414]",
  working: "bg-sun-tint text-sun-ink",
};

/** Status chip; a stuck import shows as failed. */
export function StatusChip({ video, count }: { video: VideoImport; count?: number }) {
  const t = useTranslations("imports");
  const { isStuck } = useVideos();
  const { statusLabel } = useImportTexts();
  const failed = video.status === "failed" || isStuck(video);
  const tint = failed ? STATUS_TINT.failed : video.status === "ready" ? STATUS_TINT.ready : STATUS_TINT.working;
  const text = failed
    ? t("status.failed")
    : video.status === "ready" && count !== undefined
      ? t("readyWith", { places: t("places", { count }) })
      : statusLabel(video);
  return (
    <span role="status" className={`w-fit rounded-full px-2 py-0.5 text-[11px] font-medium ${tint}`}>
      {text}
    </span>
  );
}

/** Soft notice for `readyNote`. */
export function ReadyNote({ text }: { text: string }) {
  return (
    <p role="note" className="rounded-2xl border border-line bg-sun-tint p-3 text-sm text-sun-ink">
      {text}
    </p>
  );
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

/** The words that describe an import, in the page's language. */
export function useImportTexts() {
  const t = useTranslations("imports");
  const tl = useTranslations("labels");
  const problem = (stored: string) => {
    const key = problemOf(stored);
    return key ? t(`problem.${key}`) : stored;
  };
  return {
    /** A finished import's caveat, e.g. places found from the caption only because the video wouldn't download. */
    readyNote: (video: VideoImport): string | null =>
      video.status === "ready" && video.error ? problem(video.error) : null,
    /** The error text for a failed or stuck import. */
    failureText(video: VideoImport, stuck: boolean): string | null {
      if (stuck) return t("stuck");
      if (video.status !== "failed") return null;
      return video.error ? problem(video.error) : t("somethingWrongShort");
    },
    /** Short label for the import list and detail header: "TikTok", "Article · timeout.com", "Pasted text". */
    kindLabel(video: VideoImport): string {
      const platform = video.platform ?? "other";
      const site = platform === "article" || (platform === "text" && video.url) ? siteOf(video.url) : null;
      if (site) return `${tl("platform.article")} · ${site}`;
      return platform === "tiktok" || platform === "instagram" ? VIDEO_PLATFORMS[platform] : tl(`platform.${platform}`);
    },
    /** Text imports are read, not downloaded and transcribed. */
    statusLabel(video: VideoImport): string {
      if (isTextImport(video.platform)) {
        if (video.status === "downloading") return video.platform === "article" ? t("readingArticle") : t("readingText");
        if (video.status === "transcribing") return t("analyzing");
      }
      return t(`status.${video.status}`);
    },
  };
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
  const t = useTranslations("imports");
  const tc = useTranslations("common");
  const { importText } = useVideos();
  const locale = useLocale();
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
        {replaceId ? t("pasteArticle") : t("pasteAny")}
      </label>
      <textarea id={fieldId} dir="auto" value={text} onChange={(e) => setText(e.target.value)} autoFocus={autoFocus}
        rows={7} maxLength={PASTED_TEXT_MAX + 2000}
        className="min-h-40 resize-y rounded-xl border border-line bg-surface p-3 text-sm leading-relaxed" />
      <div className="flex flex-wrap items-center justify-between gap-2">
        <span className="text-xs text-muted">
          {length < PASTED_TEXT_MIN
            ? t("atLeast", { count: PASTED_TEXT_MIN })
            : length > PASTED_TEXT_MAX
              ? t("onlyFirst", { count: length.toLocaleString(locale), max: PASTED_TEXT_MAX.toLocaleString(locale) })
              : t("characters", { count: length.toLocaleString(locale) })}
        </span>
        <div className="flex gap-2">
          {onCancel && <button type="button" onClick={onCancel} className="btn btn-soft h-11 px-4 text-sm">{tc("cancel")}</button>}
          <button type="submit" disabled={pending || length < PASTED_TEXT_MIN} className="btn btn-primary h-11 px-4 text-sm">
            {pending ? t("sending") : t("analyzeText")}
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
  const t = useTranslations("imports");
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
        <label htmlFor="video-url" className="text-sm font-medium">{t("pasteLink")}</label>
        <div className="flex gap-2">
          <input id="video-url" type="url" dir="ltr" inputMode="url" placeholder="https://" value={url}
            onChange={(e) => setUrl(e.target.value)} required
            className="h-11 min-w-0 flex-1 rounded-xl border border-line bg-surface px-3 text-sm" />
          <button type="submit" disabled={pending !== null}
            className="btn btn-primary h-11 shrink-0 px-4 text-sm">
            {pending === "link" ? t("sending") : t("import")}
          </button>
        </div>
      </form>
      <p className="text-xs text-muted">{t("linkHint")}</p>
      <input ref={fileRef} type="file" accept="video/*" className="sr-only" tabIndex={-1} aria-hidden="true" onChange={pick} />
      {pasting ? (
        <PasteTextBox autoFocus onCancel={() => setPasting(false)} onStarted={(id) => { setPasting(false); onStarted?.(id); }} />
      ) : (
        <>
          {!compact && <p className="text-xs text-muted">{t("uploadHint")}</p>}
          <div className="grid grid-cols-2 gap-2">
            <button type="button" disabled={pending !== null} onClick={() => fileRef.current?.click()}
              className="btn btn-soft h-11 px-3 text-sm text-accent-ink">
              {pending === "file" ? t("uploading") : t("uploadVideo")}
            </button>
            <button type="button" disabled={pending !== null} onClick={() => setPasting(true)}
              className="btn btn-soft h-11 px-3 text-sm text-accent-ink">
              {t("pasteText")}
            </button>
          </div>
        </>
      )}
    </div>
  );
}

/** One candidate place: name, category, quote, and whether the map found it. */
export function CandidateInfo({ c }: { c: VideoCandidate }) {
  const t = useTranslations("imports");
  const tl = useTranslations("labels");
  const found = c.lat !== null && c.lng !== null;
  return (
    <span className="flex min-w-0 flex-1 flex-col gap-1">
      <span className="flex flex-wrap items-center gap-1.5">
        <span className="font-display text-[15px] font-bold">{c.matched_name ?? c.name}</span>
        <span className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${CATEGORY_TINT[c.category]}`}>
          {tl(`category.${c.category}`)}
        </span>
      </span>
      {c.quote && <span className="text-[13px] text-ink/80">{t("quote", { text: c.quote })}</span>}
      <span className={`text-xs ${found ? "text-accent-ink" : "text-[#8F3414]"}`}>
        {found ? (c.address ? t("verifiedAt", { address: c.address }) : t("verified")) : t("notVerified")}
      </span>
      {c.status === "accepted" && <span className="text-xs font-medium text-muted">{t("inPool")}</span>}
    </span>
  );
}
