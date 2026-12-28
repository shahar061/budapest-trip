"use client";

import { useLocale, useTranslations } from "next-intl";
import { useState } from "react";
import { isTextImport, type Place, type VideoImport } from "@trip/core";
import { CandidateInfo, PasteTextBox, needsPastedText, ReadyNote, useImportTexts } from "@/components/video-parts";
import { useVideos } from "@/lib/videos/store";

/** About 220 words a minute; at least one. */
function readingMinutes(text: string): number {
  return Math.max(1, Math.round(text.split(/\s+/).filter(Boolean).length / 220));
}

export function useNewTitle(): (v: VideoImport) => string {
  const t = useTranslations("imports");
  return (v) => (v.platform === "article" ? t("newArticle") : v.platform === "text" ? t("newText") : t("newVideo"));
}

/** "Hungarian" for "hu"; the code itself when the browser doesn't know it. */
function languageName(code: string, locale: string): string {
  try {
    return new Intl.DisplayNames(locale, { type: "language" }).of(code) ?? code;
  } catch {
    return code;
  }
}

/**
 * One import: its places to choose from, summary, tips and text. In the panel beside the pool
 * (`inPanel`) the title is on the row above, the places come first and the rest is folded.
 */
export function ImportDetail({ video, inPanel = false, onAdded }: {
  video: VideoImport;
  inPanel?: boolean;
  onAdded?: (places: Place[]) => void;
}) {
  const t = useTranslations("imports");
  const { candidatesOf, addToPool, retry, isStuck } = useVideos();
  const { failureText, kindLabel, readyNote } = useImportTexts();
  const newTitle = useNewTitle();
  const locale = useLocale();
  const candidates = candidatesOf(video.id);
  const open = candidates.filter((c) => c.status !== "accepted");
  // Places the map found start checked; the rest need a look first.
  const [unchecked, setUnchecked] = useState<Set<string>>(new Set());
  const [manualChecked, setManualChecked] = useState<Set<string>>(new Set());
  const [showFull, setShowFull] = useState(false);
  const [pending, setPending] = useState(false);
  const stuck = isStuck(video);
  const failure = failureText(video, stuck);
  const working = !failure && video.status !== "ready";
  const isText = isTextImport(video.platform);
  const what = video.platform === "article" || (video.platform === "text" && video.url) ? "article" : isText ? "text" : "video";

  const isChecked = (id: string, found: boolean) => (found ? !unchecked.has(id) : manualChecked.has(id));
  const toggle = (id: string, found: boolean) => {
    const set = found ? unchecked : manualChecked;
    const next = new Set(set);
    if (next.has(id)) next.delete(id);
    else next.add(id);
    (found ? setUnchecked : setManualChecked)(next);
  };
  const checkedIds = open.filter((c) => isChecked(c.id, c.lat !== null)).map((c) => c.id);

  async function add() {
    setPending(true);
    onAdded?.(await addToPool(checkedIds));
    setPending(false);
  }

  const transcript = video.transcript ?? "";
  const excerpt = transcript.length > 320 && !showFull ? `${transcript.slice(0, 320)}…` : transcript;

  const box = inPanel ? "" : "rounded-2xl border border-line bg-surface shadow-card p-4";

  const reading = (video.summary || video.tips.length > 0 || transcript) && (
    <div className={`grid ${inPanel ? "gap-4 pt-3" : "gap-3 lg:grid-cols-2"}`}>
      <div className="flex flex-col gap-3">
        {video.summary && (
          <section className={box}>
            <h3 className="mb-1 font-display font-bold">{t("summary")}</h3>
            <p className="text-sm">{video.summary}</p>
          </section>
        )}
        {video.tips.length > 0 && (
          <section className={box}>
            <h3 className="mb-1 font-display font-bold">{t(`tips.${what}`)}</h3>
            <ul className="list-disc space-y-1 ps-5 text-sm">
              {video.tips.map((tip, i) => <li key={i}>{tip}</li>)}
            </ul>
          </section>
        )}
      </div>
      {transcript && (
        <section className={box}>
          <div className="mb-1 flex items-center justify-between gap-2">
            <h3 className="font-display font-bold">{t(`excerpt.${what}`)}</h3>
            {video.language && <span className="text-xs text-muted">{t("sourceLanguage", { language: languageName(video.language, locale) })}</span>}
          </div>
          <p className="whitespace-pre-line text-sm text-ink/80" dir="auto">{excerpt}</p>
          {transcript.length > 320 && (
            <button type="button" onClick={() => setShowFull(!showFull)} className="link-action mt-2 px-2 py-1 text-sm">
              {showFull ? t("showLess") : isText ? t("showText") : t("showTranscript")}
            </button>
          )}
        </section>
      )}
    </div>
  );

  const places = (candidates.length > 0 || video.status === "ready") && (
    <section className={box}>
      <div className="mb-3 flex items-center justify-between gap-2">
        <h3 className="font-display font-bold">{t("foundPlaces")}</h3>
        <span className="text-xs text-muted">{t("chooseHint")}</span>
      </div>
      {candidates.length === 0 && <p className="text-sm text-muted">{isText ? t("noneInText") : t("noneInVideo")}</p>}
      <div className="flex flex-col gap-2">
        {candidates.map((c) => {
          const found = c.lat !== null;
          const done = c.status === "accepted";
          return (
            <label key={c.id} className={`flex items-start gap-3 rounded-xl border border-line p-3 ${done ? "opacity-60" : "cursor-pointer hover:bg-ground"}`}>
              <input type="checkbox" className="mt-1 size-5 accent-accent" disabled={done}
                checked={done || isChecked(c.id, found)} onChange={() => toggle(c.id, found)} />
              <CandidateInfo c={c} />
            </label>
          );
        })}
      </div>
      {open.length > 0 && (
        <div className="mt-4 flex flex-wrap items-center gap-3">
          <button type="button" onClick={add} disabled={pending || checkedIds.length === 0}
            className="btn btn-primary h-11 px-5 text-sm">
            {pending ? t("adding") : t("addToPool", { count: checkedIds.length })}
          </button>
          <span className="text-xs text-muted">{t("uncheckedHint")}</span>
        </div>
      )}
    </section>
  );

  return (
    <>
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="flex flex-col gap-1">
          {!inPanel && <h2 className="font-display text-xl font-bold">{video.title ?? (failure ? t("noTitle") : newTitle(video))}</h2>}
          <p className="text-xs text-muted">
            {!inPanel && `${kindLabel(video)} · `}
            {isText && transcript && `${t("readingTime", { count: readingMinutes(transcript) })} · `}
            {t("importedOn", { date: new Date(video.created_at).toLocaleDateString(locale, { day: "numeric", month: "numeric" }) })}
          </p>
        </div>
        {video.url && (
          <a href={video.url} target="_blank" rel="noreferrer" className="text-sm font-medium text-accent underline">
            {isText ? t("openArticle") : t("openVideo")}
          </a>
        )}
      </div>

      {readyNote(video) && <ReadyNote text={readyNote(video)!} />}
      {failure && (
        <div role="alert" className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-[#F2C4B3] bg-[#FDECE4] p-4 text-sm text-[#8F3414]">
          <span className="min-w-0 flex-1">{failure}</span>
          {video.platform !== "upload" && (
            <button type="button" onClick={() => retry(video.id)} className="btn btn-dark h-10 px-4">{t("tryAgain")}</button>
          )}
        </div>
      )}

      {needsPastedText(video, stuck) && (
        <section className="rounded-2xl border border-line bg-surface shadow-card p-4">
          <PasteTextBox replaceId={video.id} />
        </section>
      )}

      {working && (
        <p role="status" className="rounded-2xl border border-line bg-surface shadow-card p-4 text-sm text-muted">
          {isText ? t("workingText") : t("workingVideo")}
        </p>
      )}

      {inPanel ? (
        <>
          {places}
          {reading && (
            <details>
              <summary className="flex min-h-11 cursor-pointer items-center text-sm font-medium text-accent">{t(`about.${what}`)}</summary>
              {reading}
            </details>
          )}
        </>
      ) : (
        <>
          {reading}
          {places}
        </>
      )}
    </>
  );
}
