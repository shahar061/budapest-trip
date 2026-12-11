"use client";

import { useState } from "react";
import { VIDEO_PLATFORMS, type VideoImport } from "@trip/core";
import { CandidateInfo, ImportForm, StatusChip, failureText, ReadyNote, readyNote } from "@/components/video-parts";
import { useVideos } from "@/lib/videos/store";

const LANGUAGES: Record<string, string> = { en: "אנגלית", he: "עברית", hu: "הונגרית", de: "גרמנית", fr: "צרפתית", es: "ספרדית", it: "איטלקית", ru: "רוסית" };

function importedOn(iso: string): string {
  return new Date(iso).toLocaleDateString("he-IL", { day: "numeric", month: "numeric" });
}

/** Desktop inbox: imports on the right, the selected import's summary and places on the left. */
export function VideosScreen() {
  const { imports, candidatesOf } = useVideos();
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const selected = imports.find((v) => v.id === selectedId) ?? imports[0] ?? null;
  const newPlaces = imports.reduce((n, v) => n + candidatesOf(v.id).filter((c) => c.status !== "accepted").length, 0);

  return (
    <div className="flex min-h-0 flex-1 flex-col md:flex-row">
      <aside aria-label="סרטונים שיובאו" className="flex flex-col gap-4 border-b border-line bg-surface p-4 md:w-[340px] md:shrink-0 md:border-b-0 md:border-e">
        <div>
          <h1 className="font-display text-xl font-bold">סרטונים</h1>
          <p className="text-xs text-muted">
            {imports.length} סרטונים · {newPlaces} מקומות שעוד לא נוספו
          </p>
        </div>
        <ImportForm onStarted={setSelectedId} compact />
        <ul className="flex flex-col gap-1.5">
          {imports.length === 0 && <li className="py-6 text-center text-sm text-muted">עוד לא יובאו סרטונים.</li>}
          {imports.map((v) => {
            const active = v.id === selected?.id;
            return (
              <li key={v.id}>
                <button type="button" onClick={() => setSelectedId(v.id)} aria-current={active ? "true" : undefined}
                  className={`flex w-full flex-col items-start gap-1 rounded-xl border p-3 text-start ${active ? "border-teal bg-teal-tint/50" : "border-line bg-surface hover:bg-ground"}`}>
                  <span className="text-[11px] font-medium text-muted">{VIDEO_PLATFORMS[v.platform ?? "other"]}</span>
                  <span className="line-clamp-2 text-sm font-bold">{v.title ?? (v.status === "failed" ? "[כותרת לא זמינה]" : "סרטון חדש")}</span>
                  <StatusChip video={v} count={candidatesOf(v.id).length} />
                </button>
              </li>
            );
          })}
        </ul>
      </aside>

      <main className="flex min-w-0 flex-1 flex-col gap-4 p-4 md:p-6">
        {selected ? <ImportDetail key={selected.id} video={selected} /> : (
          <p className="py-16 text-center text-muted">הדביקו קישור לסרטון כדי להתחיל.</p>
        )}
      </main>
    </div>
  );
}

function ImportDetail({ video }: { video: VideoImport }) {
  const { candidatesOf, addToPool, retry, isStuck } = useVideos();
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
    await addToPool(checkedIds);
    setPending(false);
  }

  const transcript = video.transcript ?? "";
  const excerpt = transcript.length > 320 && !showFull ? `${transcript.slice(0, 320)}…` : transcript;

  return (
    <>
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="flex flex-col gap-1">
          <h2 className="font-display text-xl font-bold">{video.title ?? "סרטון חדש"}</h2>
          <p className="text-xs text-muted">
            {VIDEO_PLATFORMS[video.platform ?? "other"]} · יובא ב־{importedOn(video.created_at)}
          </p>
        </div>
        {video.url && (
          <a href={video.url} target="_blank" rel="noreferrer" className="text-sm font-medium text-teal underline">פתיחת הסרטון המקורי</a>
        )}
      </div>

      {readyNote(video) && <ReadyNote text={readyNote(video)!} />}
      {failure && (
        <div role="alert" className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-[#F2C4B3] bg-[#FDECE4] p-4 text-sm text-[#8F3414]">
          <span>{failure}</span>
          {video.platform !== "upload" && (
            <button type="button" onClick={() => retry(video.id)} className="btn btn-dark h-10 px-4">ניסיון נוסף</button>
          )}
        </div>
      )}

      {working && <p role="status" className="rounded-2xl border border-line bg-surface shadow-card p-4 text-sm text-muted">מעבדים את הסרטון. התוצאות יופיעו כאן לבד, אפשר להמשיך לעבוד.</p>}

      {(video.summary || video.tips.length > 0 || transcript) && (
        <div className="grid gap-3 lg:grid-cols-2">
          <div className="flex flex-col gap-3">
            {video.summary && (
              <section className="rounded-2xl border border-line bg-surface shadow-card p-4">
                <h3 className="mb-1 font-display font-bold">סיכום</h3>
                <p className="text-sm">{video.summary}</p>
              </section>
            )}
            {video.tips.length > 0 && (
              <section className="rounded-2xl border border-line bg-surface shadow-card p-4">
                <h3 className="mb-1 font-display font-bold">טיפים מהסרטון</h3>
                <ul className="list-disc space-y-1 ps-5 text-sm">
                  {video.tips.map((t, i) => <li key={i}>{t}</li>)}
                </ul>
              </section>
            )}
          </div>
          {transcript && (
            <section className="rounded-2xl border border-line bg-surface shadow-card p-4">
              <div className="mb-1 flex items-center justify-between gap-2">
                <h3 className="font-display font-bold">תמלול</h3>
                {video.language && <span className="text-xs text-muted">שפת מקור: {LANGUAGES[video.language] ?? video.language}</span>}
              </div>
              <p className="whitespace-pre-line text-sm text-ink/80" dir="auto">{excerpt}</p>
              {transcript.length > 320 && (
                <button type="button" onClick={() => setShowFull(!showFull)} className="link-action mt-2 px-2 py-1 text-sm">
                  {showFull ? "הצגת פחות" : "הצגת התמלול המלא"}
                </button>
              )}
            </section>
          )}
        </div>
      )}

      {(candidates.length > 0 || video.status === "ready") && (
        <section className="rounded-2xl border border-line bg-surface shadow-card p-4">
          <div className="mb-3 flex items-center justify-between gap-2">
            <h3 className="font-display font-bold">מקומות שזוהו</h3>
            <span className="text-xs text-muted">סמנו מה להוסיף למאגר</span>
          </div>
          {candidates.length === 0 && <p className="text-sm text-muted">לא זוהו מקומות עם שם בסרטון.</p>}
          <div className="flex flex-col gap-2">
            {candidates.map((c) => {
              const found = c.lat !== null;
              const done = c.status === "accepted";
              return (
                <label key={c.id} className={`flex items-start gap-3 rounded-xl border border-line p-3 ${done ? "opacity-60" : "cursor-pointer hover:bg-ground"}`}>
                  <input type="checkbox" className="mt-1 size-5 accent-teal" disabled={done}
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
                {pending ? "מוסיף…" : checkedIds.length === 1 ? "הוספת מקום אחד למאגר" : `הוספת ${checkedIds.length} מקומות למאגר`}
              </button>
              <span className="text-xs text-muted">מקומות שלא סומנו לא יתווספו. מקום שלא נמצא במפה יתווסף בלי מיקום.</span>
            </div>
          )}
        </section>
      )}
    </>
  );
}
