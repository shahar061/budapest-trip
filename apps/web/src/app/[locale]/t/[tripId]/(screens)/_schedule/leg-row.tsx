"use client";

import { useState } from "react";
import { TRAVEL_MODES, TRAVEL_MODE_SHORT, type LegSection, type RouteLeg, type TravelMode } from "@trip/core";
import { formatDuration } from "@/lib/timeline";
import { appleMapsUrl, googleMapsUrl, retryLeg, type LegPlan, type LegState } from "@/lib/routes/legs";

const MODES: TravelMode[] = ["walk", "transit", "car"];

const minutes = (sec: number) => Math.max(1, Math.round(sec / 60));
const km = (m: number) => (m < 1000 ? `${Math.round(m / 10) * 10} מ׳` : `${(m / 1000).toFixed(1)} ק״מ`);
/** "13:15" from an ISO time with offset: the local time at that place. */
const clock = (iso: string | null) => iso?.slice(11, 16) ?? null;

export function ModeIcon({ mode, className }: { mode: TravelMode | "walk"; className?: string }) {
  const common = { width: 16, height: 16, viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", strokeWidth: 2, strokeLinecap: "round" as const, strokeLinejoin: "round" as const, "aria-hidden": true, className };
  if (mode === "walk") return <svg {...common}><circle cx="13" cy="4" r="2" /><path d="M10 22l2-7 3 3v4M8 12l2-4 4 1 2 4" /></svg>;
  if (mode === "transit") return <svg {...common}><rect x="5" y="3" width="14" height="14" rx="3" /><path d="M5 11h14M8 21l2-4M16 21l-2-4" /></svg>;
  return <svg {...common}><path d="M5 16v-5l2-5h10l2 5v5M3 16h18M7 19v-3M17 19v-3" /></svg>;
}

export function LineBadge({ line }: { line: NonNullable<LegSection["line"]> }) {
  return (
    <span className="inline-flex h-5 items-center rounded-md px-1.5 text-[11px] font-bold leading-none"
      style={{ background: line.color ?? "#1d2753", color: line.textColor ?? "#ffffff" }}>
      {line.name}
    </span>
  );
}

function Summary({ plan, state }: { plan: LegPlan; state: LegState }) {
  if (state.status === "loading") return <span className="text-muted">מחשב מסלול… · {km(plan.straightM)} בקו ישר</span>;
  if (state.status === "error") return <span className="text-[#8F3414]">{state.message}</span>;
  if (state.status === "none") {
    return <span className="text-muted">{plan.mode === "transit" ? "אין כאן נתוני תחבורה ציבורית" : "לא נמצא מסלול"} · {km(plan.straightM)}</span>;
  }
  const leg = state.leg;
  const lines = leg.sections.flatMap((s) => (s.line ? [s.line] : []));
  const leave = clock(leg.departure);
  return (
    <span className="flex flex-wrap items-center gap-1">
      {lines.length > 0
        ? lines.map((l, i) => <LineBadge key={i} line={l} />)
        : <span>{TRAVEL_MODES[leg.mode]}</span>}
      <b className="font-semibold">{formatDuration(minutes(leg.durationSec))}</b>
      {leg.lengthM != null && leg.mode !== "transit" && <span className="text-muted">· {km(leg.lengthM)}</span>}
      {leave && <span className="text-muted">· יציאה {leave}</span>}
    </span>
  );
}

function Steps({ leg }: { leg: RouteLeg }) {
  if (leg.mode !== "transit") return null;
  return (
    <ol className="flex flex-col gap-1 text-xs leading-snug text-[#3a4466]">
      {leg.sections.map((s, i) => (
        <li key={i} className="flex items-start gap-1.5">
          {s.line ? <LineBadge line={s.line} /> : <ModeIcon mode="walk" className="mt-px shrink-0 text-teal-ink" />}
          <span>
            {s.line ? (
              <>
                {s.line.headsign && <>לכיוון {s.line.headsign} · </>}
                {s.stops} {s.stops === 1 ? "תחנה" : "תחנות"}
                {s.from && <> · עולים ב־<span dir="auto">{s.from}</span>{clock(s.departure) && ` ${clock(s.departure)}`}</>}
                {s.to && <> · יורדים ב־<span dir="auto">{s.to}</span></>}
              </>
            ) : (
              <>הליכה {formatDuration(minutes(s.durationSec))}{s.to && i < leg.sections.length - 1 && <> אל <span dir="auto">{s.to}</span></>}</>
            )}
          </span>
        </li>
      ))}
    </ol>
  );
}

/** The way from one stop to the next, between their rows: summary, and when opened a mode picker, steps and map links. */
export function LegRow({ plan, url, state, color, onMode }: {
  plan: LegPlan; url: string; state: LegState; color: string; onMode: (mode: TravelMode | null) => void;
}) {
  const [open, setOpen] = useState(false);
  return (
    <li className="list-none ms-[22px] border-s-2 py-1 ps-3" style={{ borderColor: color }}>
      <button type="button" onClick={() => setOpen((o) => !o)} aria-expanded={open}
        className="flex min-h-9 w-full items-center gap-2 rounded-lg px-1 text-start text-[13px] hover:bg-teal-tint">
        <ModeIcon mode={plan.mode} className="shrink-0 text-teal-ink" />
        <span className="min-w-0 flex-1"><Summary plan={plan} state={state} /></span>
        <svg aria-hidden="true" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"
          className={`shrink-0 text-muted transition-transform ${open ? "rotate-180" : ""}`}><path d="M6 9l6 6 6-6" /></svg>
      </button>

      {open && (
        <div className="mt-1 flex flex-col gap-2 rounded-xl border border-line bg-surface p-2.5 shadow-card">
          <div role="group" aria-label="איך מגיעים" className="flex gap-1 rounded-lg bg-ground p-0.5">
            {MODES.map((m) => (
              <button key={m} type="button" aria-pressed={plan.mode === m}
                onClick={() => onMode(m === plan.mode && !plan.auto ? null : m)}
                className={`flex h-8 flex-1 items-center justify-center gap-1 rounded-md text-xs ${
                  plan.mode === m ? "bg-surface font-bold shadow-card" : "text-muted"}`}>
                <ModeIcon mode={m} />{TRAVEL_MODE_SHORT[m]}
              </button>
            ))}
          </div>
          {plan.auto && <p className="text-[11px] text-muted">נבחר לפי המרחק. בחרו אחר כדי לשמור לשניכם.</p>}
          {state.status === "ok" && <Steps leg={state.leg} />}
          {state.status === "error" && (
            <button type="button" onClick={() => retryLeg(url)} className="link-action self-start px-1 text-xs">נסו שוב</button>
          )}
          <div className="flex gap-1.5">
            <a href={googleMapsUrl(plan)} target="_blank" rel="noreferrer" className="btn btn-outline h-9 flex-1 text-xs">ניווט בגוגל מפות</a>
            <a href={appleMapsUrl(plan)} target="_blank" rel="noreferrer" className="btn btn-outline h-9 flex-1 text-xs">אפל מפות</a>
          </div>
          {state.status === "ok" && state.leg.attributions.length > 0 && (
            <p className="text-[10px] leading-tight text-muted" dir="auto">
              {state.leg.attributions.map((a, i) => (
                <span key={i}>{i > 0 && " · "}{a.href ? <a href={a.href} target="_blank" rel="noreferrer" className="underline">{a.text}</a> : a.text}</span>
              ))}
            </p>
          )}
        </div>
      )}
    </li>
  );
}
