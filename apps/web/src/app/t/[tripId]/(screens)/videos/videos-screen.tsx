"use client";

import { useState } from "react";
import { isTextImport, type VideoImport } from "@trip/core";
import { CandidateInfo, ImportForm, KindIcon, PasteTextBox, StatusChip, failureText, kindLabel, needsPastedText, ReadyNote, readyNote } from "@/components/video-parts";
import { useVideos } from "@/lib/videos/store";

const LANGUAGES: Record<string, string> = { en: "אנגלית", he: "עברית", hu: "הונגרית", de: "גרמנית", fr: "צרפתית", es: "ספרדית", it: "איטלקית", ru: "רוסית" };

function importedOn(iso: string): string {
  return new Date(iso).toLocaleDateString("he-IL", { day: "numeric", month: "numeric" });
}

/** About 220 words a minute; at least one. */
function readingMinutes(text: string): number {
  return Math.max(1, Math.round(text.split(/\s+/).filter(Boolean).length / 220));
}

type Filter = "all" | "videos" | "texts";

/** Desktop inbox: imports (videos, articles, pasted text) on the right, the selected one's summary and places on the left. */
export function VideosScreen() {
  const { imports, candidatesOf } = useVideos();
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [filter, setFilter] = useState<Filter>("all");
  const texts = imports.filter((v) => isTextImport(v.platform));
  const counts: Record<Filter, number> = { all: imports.length, videos: imports.length - texts.length, texts: texts.length };
  const shown = filter === "all" ? imports : filter === "texts" ? texts : imports.filter((v) => !isTextImport(v.platform));
  const selected = imports.find((v) => v.id === selectedId) ?? shown[0] ?? null;
  const newPlaces = imports.reduce((n, v) => n + candidatesOf(v.id).filter((c) => c.status !== "accepted").length, 0);
  const FILTERS: [Filter, string][] = [["all", "הכל"], ["videos", "סרטונים"], ["texts", "כתבות"]];

  function started(id: string) {
    setSelectedId(id);
    setFilter("all");
  }

  return (
    <div className="flex min-h-0 flex-1 flex-col md:flex-row">
      <aside aria-label="פריטים שיובאו" className="flex flex-col gap-4 border-b border-line bg-surface p-4 md:w-[340px] md:shrink-0 md:border-b-0 md:border-e">
        <div>
          <h1 className="font-display text-xl font-bold">ייבוא</h1>
          <p className="text-xs text-muted">
            {imports.length} סרטונים וכתבות · {newPlaces} מקומות שעוד לא נוספו
          </p>
        </div>
        <ImportForm onStarted={started} compact />
        {imports.length > 0 && (
          <div role="group" aria-label="סינון לפי סוג" className="flex gap-1 rounded-xl bg-ground p-1">
            {FILTERS.map(([key, label]) => (
              <button key={key} type="button" aria-pressed={filter === key} onClick={() => setFilter(key)}
                className={`h-9 flex-1 rounded-lg text-[13px] ${filter === key ? "bg-surface font-bold shadow-card" : "font-medium text-muted hover:text-ink"}`}>
                {label} · {counts[key]}
              </button>
            ))}
          </div>
        )}
        <ul className="flex flex-col gap-1.5">
          {imports.length === 0 && <li className="py-6 text-center text-sm text-muted">עוד לא יובאו סרטונים או כתבות.</li>}
          {imports.length > 0 && shown.length === 0 && <li className="py-6 text-center text-sm text-muted">אין כאן עדיין פריטים מהסוג הזה.</li>}
          {shown.map((v) => {
            const active = v.id === selected?.id;
            return (
              <li key={v.id}>
                <button type="button" onClick={() => setSelectedId(v.id)} aria-current={active ? "true" : undefined}
                  className={`flex w-full flex-col items-start gap-1 rounded-xl border p-3 text-start ${active ? "border-teal bg-teal-tint/50" : "border-line bg-surface hover:bg-ground"}`}>
                  <span className="inline-flex items-center gap-1 text-[11px] font-medium text-muted"><KindIcon video={v} />{kindLabel(v)}</span>
                  <span className="line-clamp-2 text-sm font-bold">{v.title ?? (v.status === "failed" ? "[כותרת לא זמינה]" : newTitle(v))}</span>
                  <StatusChip video={v} count={candidatesOf(v.id).length} />
                </button>
              </li>
            );
          })}
        </ul>
      </aside>

      <main className="flex min-w-0 flex-1 flex-col gap-4 p-4 md:p-6">
        {selected ? <ImportDetail key={selected.id} video={selected} /> : (
          <p className="py-16 text-center text-muted">הדביקו קישור לסרטון או לכתבה כדי להתחיל.</p>
        )}
      </main>
    </div>
  );
}

function newTitle(v: VideoImport): string {
  return v.platform === "article" ? "כתבה חדשה" : v.platform === "text" ? "טקסט חדש" : "סרטון חדש";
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
  const isText = isTextImport(video.platform);
  const fromWhat = video.platform === "article" || (video.platform === "text" && video.url) ? "מהכתבה" : isText ? "מהטקסט" : "מהסרטון";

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
          <h2 className="font-display text-xl font-bold">{video.title ?? (failure ? "[כותרת לא זמינה]" : newTitle(video))}</h2>
          <p className="text-xs text-muted">
            {kindLabel(video)}
            {isText && transcript && ` · ${readingMinutes(transcript)} דקות קריאה`}
            {" "}· יובא ב־{importedOn(video.created_at)}
          </p>
        </div>
        {video.url && (
          <a href={video.url} target="_blank" rel="noreferrer" className="text-sm font-medium text-teal underline">
            {isText ? "פתיחת הכתבה המקורית" : "פתיחת הסרטון המקורי"}
          </a>
        )}
      </div>

      {readyNote(video) && <ReadyNote text={readyNote(video)!} />}
      {failure && (
        <div role="alert" className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-[#F2C4B3] bg-[#FDECE4] p-4 text-sm text-[#8F3414]">
          <span className="min-w-0 flex-1">{failure}</span>
          {video.platform !== "upload" && (
            <button type="button" onClick={() => retry(video.id)} className="btn btn-dark h-10 px-4">ניסיון נוסף</button>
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
          {isText ? "קוראים את הטקסט" : "מעבדים את הסרטון"}. התוצאות יופיעו כאן לבד, אפשר להמשיך לעבוד.
        </p>
      )}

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
                <h3 className="mb-1 font-display font-bold">טיפים {fromWhat}</h3>
                <ul className="list-disc space-y-1 ps-5 text-sm">
                  {video.tips.map((t, i) => <li key={i}>{t}</li>)}
                </ul>
              </section>
            )}
          </div>
          {transcript && (
            <section className="rounded-2xl border border-line bg-surface shadow-card p-4">
              <div className="mb-1 flex items-center justify-between gap-2">
                <h3 className="font-display font-bold">{isText ? `מתוך ${fromWhat.slice(1)}` : "תמלול"}</h3>
                {video.language && <span className="text-xs text-muted">שפת מקור: {LANGUAGES[video.language] ?? video.language}</span>}
              </div>
              <p className="whitespace-pre-line text-sm text-ink/80" dir="auto">{excerpt}</p>
              {transcript.length > 320 && (
                <button type="button" onClick={() => setShowFull(!showFull)} className="link-action mt-2 px-2 py-1 text-sm">
                  {showFull ? "הצגת פחות" : isText ? "הצגת הטקסט המלא" : "הצגת התמלול המלא"}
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
          {candidates.length === 0 && <p className="text-sm text-muted">לא זוהו מקומות עם שם {isText ? "בטקסט" : "בסרטון"}.</p>}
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
