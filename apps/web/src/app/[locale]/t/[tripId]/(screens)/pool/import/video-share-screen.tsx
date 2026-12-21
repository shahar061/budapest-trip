"use client";

import Link from "next/link";
import { useTripHref } from "@/lib/use-trip-path";
import { useEffect, useRef, useState } from "react";
import { isTextImport, type VideoImport } from "@trip/core";
import { CandidateInfo, ImportForm, PasteTextBox, failureText, needsPastedText, ReadyNote, readyNote } from "@/components/video-parts";
import { useVideos } from "@/lib/videos/store";

const DONE_AFTER = [["transcribing", "extracting", "ready"], ["extracting", "ready"], ["ready"]] as const;
const VIDEO_STEPS = ["הורדה", "תמלול", "זיהוי מקומות"];
const TEXT_STEPS = ["קריאה", "ניתוח", "זיהוי מקומות"];
const ACTIVE: Record<string, number> = { queued: 0, downloading: 0, transcribing: 1, extracting: 2 };

function Progress({ video }: { video: VideoImport }) {
  return (
    <section aria-label="התקדמות העיבוד" className="flex flex-col gap-3 rounded-2xl border border-line bg-surface shadow-card p-4">
      <ol className="flex items-center gap-2">
        {(isTextImport(video.platform) ? TEXT_STEPS : VIDEO_STEPS).map((label, i) => {
          const done = (DONE_AFTER[i] as readonly string[]).includes(video.status);
          const active = ACTIVE[video.status] === i;
          return (
            <li key={label} className="flex flex-1 items-center gap-2">
              <span aria-hidden="true" className={`flex size-7 shrink-0 items-center justify-center rounded-full text-xs font-bold ${
                done ? "bg-teal text-white" : active ? "animate-pulse bg-sun text-ink" : "bg-ground text-muted"}`}>
                {done ? "✓" : i + 1}
              </span>
              <span className={`text-xs ${active ? "font-bold" : "text-muted"}`}>
                {label}
                <span className="sr-only">{done ? " (הושלם)" : active ? " (בתהליך)" : ""}</span>
              </span>
            </li>
          );
        })}
      </ol>
      {video.status !== "ready" && <p className="text-xs text-muted">אפשר לסגור את המסך, התוצאות יחכו בעמוד הייבוא.</p>}
    </section>
  );
}

/** Phone import screen: paste or upload, watch progress, add found places one by one. */
export function VideoShareScreen({ sharedUrl }: { sharedUrl: string }) {
  const href = useTripHref();
  const { imports, candidatesOf, importLink, addToPool, retry, isStuck } = useVideos();
  const [currentId, setCurrentId] = useState<string | null>(null);
  const [adding, setAdding] = useState<string | null>(null);
  const autoStarted = useRef(false);

  // A link shared into the app starts right away.
  useEffect(() => {
    if (!sharedUrl || autoStarted.current) return;
    autoStarted.current = true;
    importLink(sharedUrl).then((id) => id && setCurrentId(id));
  }, [sharedUrl, importLink]);

  const video = imports.find((v) => v.id === currentId) ?? null;
  const candidates = video ? candidatesOf(video.id) : [];
  const failure = video ? failureText(video, isStuck(video)) : null;

  async function add(id: string) {
    setAdding(id);
    await addToPool([id]);
    setAdding(null);
  }

  return (
    <>
      <header className="flex items-center gap-2 border-b border-line bg-surface px-2 py-2">
        <Link href={href("/pool")} aria-label="חזרה למאגר" className="btn btn-ghost size-11 text-ink">
          <svg aria-hidden="true" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M9 6l6 6-6 6" />
          </svg>
        </Link>
        <h1 className="font-display text-lg font-bold">ייבוא מסרטון או כתבה</h1>
        <Link href={href("/videos")} className="link-action ms-auto px-3 py-1.5 text-sm">כל הייבואים</Link>
      </header>

      <main className="flex flex-col gap-4 p-4">
        {!video && <ImportForm onStarted={setCurrentId} initialUrl={sharedUrl} />}

        {video && (
          <>
            <p className="truncate text-sm text-muted" dir="ltr">{video.url ?? (video.platform === "text" ? "טקסט שהודבק" : "קובץ שהועלה")}</p>
            {readyNote(video) && <ReadyNote text={readyNote(video)!} />}
            {failure ? (
              <div role="alert" className="flex flex-col gap-3 rounded-2xl border border-[#F2C4B3] bg-[#FDECE4] p-4 text-sm text-[#8F3414]">
                <span>{failure}</span>
                <div className="flex gap-2">
                  {video.platform !== "upload" && (
                    <button type="button" onClick={() => retry(video.id)} className="btn btn-dark h-11 px-4">ניסיון נוסף</button>
                  )}
                  <button type="button" onClick={() => setCurrentId(null)} className="btn btn-soft h-11 px-4">ייבוא אחר</button>
                </div>
              </div>
            ) : (
              <Progress video={video} />
            )}
            {needsPastedText(video, isStuck(video)) && (
              <section className="rounded-2xl border border-line bg-surface shadow-card p-4">
                <PasteTextBox replaceId={video.id} />
              </section>
            )}

            {video.summary && <p className="text-sm">{video.summary}</p>}

            {(candidates.length > 0 || video.status === "ready") && (
              <section className="flex flex-col gap-2">
                <div className="flex items-center justify-between">
                  <h2 className="font-display font-bold">{video.status === "ready" ? "נמצאו" : "נמצאו עד עכשיו"}</h2>
                  <span className="text-xs text-muted">{candidates.length === 1 ? "מקום אחד" : `${candidates.length} מקומות`}</span>
                </div>
                {candidates.length === 0 && <p className="text-sm text-muted">לא זוהו מקומות עם שם {isTextImport(video.platform) ? "בטקסט" : "בסרטון"}.</p>}
                {candidates.map((c) => (
                  <div key={c.id} className="flex items-start gap-3 rounded-xl border border-line bg-surface shadow-card p-3">
                    <CandidateInfo c={c} />
                    {c.status !== "accepted" && (
                      <button type="button" onClick={() => add(c.id)} disabled={adding !== null}
                        className="btn btn-primary h-10 shrink-0 px-4 text-sm">
                        {adding === c.id ? "…" : "הוספה"}
                      </button>
                    )}
                  </div>
                ))}
              </section>
            )}

            {video.status === "ready" && (
              <button type="button" onClick={() => setCurrentId(null)} className="btn btn-soft h-11 text-sm text-teal-ink">
                ייבוא נוסף
              </button>
            )}
          </>
        )}
      </main>
    </>
  );
}
