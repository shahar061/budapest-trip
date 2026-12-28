"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useState } from "react";
import type { LegSection, RouteLeg, TravelMode } from "@trip/core";
import { appleMapsUrl, googleMapsUrl, retryLeg, type LegPlan, type LegState } from "@/lib/routes/legs";

const MODES: TravelMode[] = ["walk", "transit", "car"];

const minutes = (sec: number) => Math.max(1, Math.round(sec / 60));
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
  const te = useTranslations("errors");
  const t = useTranslations("schedule");
  const tl = useTranslations("labels");
  const f = useFormat();
  if (state.status === "loading") return <span className="text-muted">{t("computing", { distance: f.distance(plan.straightM) })}</span>;
  if (state.status === "error") return <span className="text-[#8F3414]">{state.offline ? te("offline") : state.message ?? te("routeFailed")}</span>;
  if (state.status === "none") {
    return <span className="text-muted">{plan.mode === "transit" ? t("noTransit") : t("noRoute")} · {f.distance(plan.straightM)}</span>;
  }
  const leg = state.leg;
  const lines = leg.sections.flatMap((s) => (s.line ? [s.line] : []));
  const leave = clock(leg.departure);
  return (
    <span className="flex flex-wrap items-center gap-1">
      {lines.length > 0
        ? lines.map((l, i) => <LineBadge key={i} line={l} />)
        : <span>{tl(`travel.${leg.mode}`)}</span>}
      <b className="font-semibold">{f.duration(minutes(leg.durationSec))}</b>
      {leg.lengthM != null && leg.mode !== "transit" && <span className="text-muted">· {f.distance(leg.lengthM)}</span>}
      {leave && <span className="text-muted">· {t("leaveAt", { time: leave })}</span>}
    </span>
  );
}

function Steps({ leg }: { leg: RouteLeg }) {
  const t = useTranslations("schedule");
  const f = useFormat();
  if (leg.mode !== "transit") return null;
  return (
    <ol className="flex flex-col gap-1 text-xs leading-snug text-[#3a4466]">
      {leg.sections.map((s, i) => (
        <li key={i} className="flex items-start gap-1.5">
          {s.line ? <LineBadge line={s.line} /> : <ModeIcon mode="walk" className="mt-px shrink-0 text-accent-ink" />}
          <span>
            {s.line ? (
              <>
                {s.line.headsign && <>{t("towards", { headsign: s.line.headsign })} · </>}
                {t("stops", { count: s.stops ?? 0 })}
                {s.from && <> · {t.rich("boardAt", { name: () => <span dir="auto">{s.from}</span> })}{clock(s.departure) && ` ${clock(s.departure)}`}</>}
                {s.to && <> · {t.rich("leaveAtStop", { name: () => <span dir="auto">{s.to}</span> })}</>}
              </>
            ) : (
              s.to && i < leg.sections.length - 1
                ? t.rich("walkTo", { duration: f.duration(minutes(s.durationSec)), name: () => <span dir="auto">{s.to}</span> })
                : t("walk", { duration: f.duration(minutes(s.durationSec)) })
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
  const t = useTranslations("schedule");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const [open, setOpen] = useState(false);
  return (
    <li className="list-none ms-[22px] border-s-2 py-1 ps-3" style={{ borderColor: color }}>
      <button type="button" onClick={() => setOpen((o) => !o)} aria-expanded={open}
        className="flex min-h-9 w-full items-center gap-2 rounded-lg px-1 text-start text-[13px] hover:bg-accent-tint">
        <ModeIcon mode={plan.mode} className="shrink-0 text-accent-ink" />
        <span className="min-w-0 flex-1"><Summary plan={plan} state={state} /></span>
        <svg aria-hidden="true" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"
          className={`shrink-0 text-muted transition-transform ${open ? "rotate-180" : ""}`}><path d="M6 9l6 6 6-6" /></svg>
      </button>

      {open && (
        <div className="mt-1 flex flex-col gap-2 rounded-xl border border-line bg-surface p-2.5 shadow-card">
          <div role="group" aria-label={t("howToGet")} className="flex gap-1 rounded-lg bg-ground p-0.5">
            {MODES.map((m) => (
              <button key={m} type="button" aria-pressed={plan.mode === m}
                onClick={() => onMode(m === plan.mode && !plan.auto ? null : m)}
                className={`flex h-8 flex-1 items-center justify-center gap-1 rounded-md text-xs ${
                  plan.mode === m ? "bg-surface font-bold shadow-card" : "text-muted"}`}>
                <ModeIcon mode={m} />{tl(`travelShort.${m}`)}
              </button>
            ))}
          </div>
          {plan.auto && <p className="text-[11px] text-muted">{t("autoMode")}</p>}
          {state.status === "ok" && <Steps leg={state.leg} />}
          {state.status === "error" && (
            <button type="button" onClick={() => retryLeg(url)} className="link-action self-start px-1 text-xs">{tc("retry")}</button>
          )}
          <div className="flex gap-1.5">
            <a href={googleMapsUrl(plan)} target="_blank" rel="noreferrer" className="btn btn-outline h-9 flex-1 text-xs">{t("googleMaps")}</a>
            <a href={appleMapsUrl(plan)} target="_blank" rel="noreferrer" className="btn btn-outline h-9 flex-1 text-xs">{t("appleMaps")}</a>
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
