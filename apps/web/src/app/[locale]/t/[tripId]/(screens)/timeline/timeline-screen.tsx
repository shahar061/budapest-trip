"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useEffect, useMemo, useState } from "react";
import Link from "next/link";
import { useTripHref } from "@/lib/use-trip-path";
import { dayColor } from "@trip/core";
import { CategoryIcon, ItemBadge, TRANSIT_ICON, WALK_ICON, itemLook } from "@/components/category-icon";
import { tripDateRange, tripMinutesNow, tripToday } from "@/lib/days";
import {
  assignLanes, buildTimeline, fmtClock, hourRange, legBetween,
  type Leg, type TimelineDay, type TimelineEntry,
} from "@/lib/timeline";
import { useTripData } from "@/lib/trip-data";

/** Read-only view of the whole trip. Desktop: hours across, days stacked. Phone: a vertical agenda. */
export function TimelineScreen() {
  const t = useTranslations("timeline");
  const href = useTripHref();
  const { days, tripName, items, placeById, destination } = useTripData();
  const timeline = useMemo(() => buildTimeline(days, items, placeById), [days, items, placeById]);
  const now = useTripNow(destination.timezone);

  return (
    <>
      <header className="flex flex-wrap items-center gap-x-5 gap-y-3 border-b border-line bg-surface px-4 py-3 md:px-5">
        <div className="flex flex-col">
          <h1 className="font-display text-xl font-bold md:hidden">{t("title")}</h1>
          <span className="text-xs text-muted tabular-nums">
            {tripName} · {tripDateRange(days[0], days[days.length - 1])}
          </span>
        </div>
        <Link href={href("/print")} prefetch={false}
          className="btn btn-outline ms-auto h-10 gap-1.5 px-3 text-sm">
          <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
            strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round">
            <path d="M7 3h7l5 5v13H7zM14 3v5h5M12 11v6M9.5 14.5 12 17l2.5-2.5" />
          </svg>
          {t("exportPdf")}
        </Link>
      </header>

      <div className="hidden md:block">
        <TimelineStrip timeline={timeline} now={now} />
      </div>
      <div className="md:hidden">
        <Agenda timeline={timeline} now={now} />
      </div>
    </>
  );
}

/** Today's date and the minute at the destination, updated every minute; null until mounted (no hydration mismatch). */
function useTripNow(timeZone: string): { day: string; minutes: number } | null {
  const [now, setNow] = useState<{ day: string; minutes: number } | null>(null);
  useEffect(() => {
    const tick = () => setNow({ day: tripToday(timeZone), minutes: tripMinutesNow(timeZone) });
    tick();
    const id = setInterval(tick, 60_000);
    return () => clearInterval(id);
  }, [timeZone]);
  return now;
}

const HOUR_PX = 72;
const LANE_PX = 46;

function TimelineStrip({ timeline, now }: { timeline: TimelineDay[]; now: { day: string; minutes: number } | null }) {
  const t = useTranslations("timeline");
  const f = useFormat();
  const { from, to } = hourRange(timeline);
  const span = (to - from) * 60;
  const pos = (min: number) => `${((min - from * 60) / span) * 100}%`;
  const hours = Array.from({ length: to - from + 1 }, (_, i) => from + i);
  const empty = timeline.every((d) => d.timed.length === 0 && d.anytime.length === 0);

  return (
    <div className="overflow-x-auto p-5">
      {empty && <EmptyNote />}
      <div className="grid grid-cols-[112px_1fr] gap-y-3" style={{ minWidth: 112 + (to - from) * HOUR_PX }}>
        {/* Hour ruler */}
        <div />
        <div className="relative h-5 text-[11px] text-muted tabular-nums" aria-hidden="true">
          {hours.map((h) => (
            <span key={h} className="absolute -translate-x-1/2 rtl:translate-x-1/2" style={{ insetInlineStart: pos(h * 60) }}>
              {String(h).padStart(2, "0")}:00
            </span>
          ))}
        </div>

        {timeline.map((d, i) => {
          const { lanes, laneOf } = assignLanes(d.timed);
          const l = f.dayLabel(d.day);
          const color = dayColor(i);
          const isToday = now?.day === d.day;
          return (
            <section key={d.day} aria-label={`${f.weekday(d.day)} ${l.full}`} className="contents">
              <div className="flex flex-col items-start gap-1 pe-3 pt-1">
                <span className="rounded-full px-2.5 py-0.5 text-xs font-bold text-white" style={{ background: color }}>
                  {f.weekday(d.day)}
                </span>
                <span className="text-sm font-medium tabular-nums">{l.full}</span>
                {isToday && <span className="text-[11px] font-bold text-accent">{t("today")}</span>}
              </div>
              <div className="flex flex-col gap-1.5 rounded-xl border border-line bg-surface shadow-card p-1.5">
                <div className="relative" style={{ height: lanes * LANE_PX }}>
                  {hours.map((h) => (
                    <span key={h} aria-hidden="true" className="absolute inset-y-0 w-px bg-line/70" style={{ insetInlineStart: pos(h * 60) }} />
                  ))}
                  {isToday && now && now.minutes >= from * 60 && now.minutes <= to * 60 && (
                    <span aria-hidden="true" className="absolute -inset-y-1 z-10 w-0.5 rounded bg-sun" style={{ insetInlineStart: pos(now.minutes) }} />
                  )}
                  <ol className="contents">
                    {d.timed.map((e) => (
                      <StripBlock key={e.item.id} entry={e} top={(laneOf.get(e.item.id) ?? 0) * LANE_PX}
                        start={pos(e.start!)} width={`${(((e.end ?? e.start! + 30) - e.start!) / span) * 100}%`} />
                    ))}
                  </ol>
                  {d.timed.length === 0 && (
                    <span className="absolute inset-0 flex items-center px-3 text-xs text-muted">{t("nothingTimed")}</span>
                  )}
                </div>
                <StripLegs timed={d.timed} pos={pos} />
                {d.anytime.length > 0 && (
                  <div className="flex flex-wrap items-center gap-1.5 border-t border-dashed border-line pt-1.5">
                    <span className="px-1 text-[11px] font-medium text-muted">{t("anytime")}</span>
                    {d.anytime.map((e) => (
                      <span key={e.item.id} className="flex items-center gap-1.5 rounded-full border border-line bg-ground py-0.5 pe-2.5 ps-0.5 text-xs">
                        <ItemBadge item={e.item} place={e.place} size={20} />
                        {f.itemTitle(e.item, e.place)}
                        {e.item.duration_minutes ? <span className="text-muted">· {f.duration(e.item.duration_minutes)}</span> : null}
                      </span>
                    ))}
                  </div>
                )}
              </div>
            </section>
          );
        })}
      </div>
    </div>
  );
}

function StripBlock({ entry, top, start, width }: { entry: TimelineEntry; top: number; start: string; width: string }) {
  const t = useTranslations("timeline");
  const f = useFormat();
  const { item, place } = entry;
  const look = itemLook(item, place);
  const title = f.itemTitle(item, place);
  const time = entry.end !== null ? `${fmtClock(entry.start!)}–${fmtClock(entry.end)}` : fmtClock(entry.start!);
  const details = [title, f.itemLabel(item, place), time, item.duration_minutes ? f.duration(item.duration_minutes) : null, place?.address, item.notes]
    .filter(Boolean).join(" · ");
  return (
    <li title={details} className="absolute z-[1] flex min-w-[88px] list-none items-center gap-1.5 overflow-hidden rounded-lg border-s-4 px-1.5 text-xs"
      style={{ top, insetInlineStart: start, width, height: LANE_PX - 6, borderColor: look.color, background: `${look.color}14` }}>
      <span style={{ color: look.color }}><CategoryIcon icon={look.icon} size={16} /></span>
      <span className="flex min-w-0 flex-col leading-tight">
        <span className="truncate font-medium">{title}</span>
        <span className="truncate text-[11px] text-muted tabular-nums">
          {time}{entry.end === null && item.duration_minutes == null ? ` · ${t("noLength")}` : ""}
        </span>
      </span>
    </li>
  );
}

/** Walking/transit estimates under the strip, centred between consecutive timed stops. */
function StripLegs({ timed, pos }: { timed: TimelineEntry[]; pos: (min: number) => string }) {
  const t = useTranslations("timeline");
  const f = useFormat();
  const legs = timed.slice(1).flatMap((next, i) => {
    const prev = timed[i];
    const leg = legBetween(prev.place, next.place);
    if (!leg) return [];
    const from = prev.end ?? prev.start!;
    const mid = (Math.min(from, next.start!) + next.start!) / 2;
    return [{ key: next.item.id, leg, mid, tight: next.start! - from < leg.minutes }];
  });
  if (legs.length === 0) return null;
  return (
    <div className="relative h-5">
      {legs.map(({ key, leg, mid, tight }) => (
        <span key={key} title={f.leg(leg) + (tight ? ` · ${t("tight")}` : "")}
          className={`absolute flex -translate-x-1/2 items-center gap-0.5 whitespace-nowrap rounded-full px-1.5 text-[10px] tabular-nums rtl:translate-x-1/2 ${
            tight ? "bg-[#FDECE4] text-[#8F3414]" : "bg-ground text-muted"}`}
          style={{ insetInlineStart: pos(mid) }}>
          <LegIcon leg={leg} size={11} />
          {leg.minutes}′
        </span>
      ))}
    </div>
  );
}

function LegIcon({ leg, size }: { leg: Leg; size: number }) {
  return (
    <svg aria-hidden="true" width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor"
      strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
      <path d={leg.mode === "walk" ? WALK_ICON : TRANSIT_ICON} />
    </svg>
  );
}

function EmptyNote() {
  const t = useTranslations("timeline");
  const href = useTripHref();
  return (
    <p className="mb-4 rounded-xl border border-dashed border-line bg-surface p-4 text-center text-sm text-muted">
      {t.rich("empty", { link: (text) => <Link href={href("")} className="font-bold text-accent">{text}</Link> })}
    </p>
  );
}

function Agenda({ timeline, now }: { timeline: TimelineDay[]; now: { day: string; minutes: number } | null }) {
  const t = useTranslations("timeline");
  const f = useFormat();
  const empty = timeline.every((d) => d.timed.length === 0 && d.anytime.length === 0);
  return (
    <div className="flex flex-col gap-5 p-4">
      {empty && <EmptyNote />}
      {timeline.map((d, i) => {
        const l = f.dayLabel(d.day);
        const isToday = now?.day === d.day;
        return (
          <section key={d.day} aria-label={`${f.weekday(d.day)} ${l.full}`} className="flex flex-col gap-2">
            <h2 className="sticky top-0 z-10 -mx-4 flex items-center gap-2 bg-ground/95 px-4 py-2 backdrop-blur">
              <span className="rounded-full px-2.5 py-0.5 text-xs font-bold text-white" style={{ background: dayColor(i) }}>{f.weekday(d.day)}</span>
              <span className="font-display font-bold tabular-nums">{l.full}</span>
              {isToday && <span className="text-xs font-bold text-accent">{t("today")}</span>}
              <span className="ms-auto text-xs text-muted">{f.items(d.timed.length + d.anytime.length)}</span>
            </h2>
            {d.timed.length === 0 && d.anytime.length === 0 && (
              <p className="rounded-xl border border-dashed border-line p-4 text-center text-sm text-muted">{t("freeDay")}</p>
            )}
            <ol className="flex flex-col">
              {d.timed.map((e, j) => {
                const next = d.timed[j + 1];
                const past = isToday && now !== null && (e.end ?? e.start!) < now.minutes;
                return (
                  <li key={e.item.id} className="list-none">
                    <AgendaRow entry={e} past={past} />
                    {next && <AgendaGap prev={e} next={next} />}
                  </li>
                );
              })}
            </ol>
            {d.anytime.length > 0 && (
              <div className="flex flex-col gap-2 rounded-xl border border-dashed border-line p-2">
                <span className="px-1 text-xs font-medium text-muted">{t("anytime")}</span>
                <ol className="flex flex-col gap-2">
                  {d.anytime.map((e) => <li key={e.item.id} className="list-none"><AgendaRow entry={e} /></li>)}
                </ol>
              </div>
            )}
          </section>
        );
      })}
    </div>
  );
}

function AgendaRow({ entry, past = false }: { entry: TimelineEntry; past?: boolean }) {
  const f = useFormat();
  const { item, place } = entry;
  const look = itemLook(item, place);
  return (
    <div className={`flex gap-3 rounded-xl border border-line bg-surface shadow-card p-3 ${past ? "opacity-60" : ""}`}
      style={{ borderInlineStartWidth: 4, borderInlineStartColor: look.color }}>
      {entry.start !== null && (
        <div className="flex w-11 shrink-0 flex-col text-sm tabular-nums">
          <span className="font-bold">{fmtClock(entry.start)}</span>
          {entry.end !== null && <span className="text-xs text-muted">{fmtClock(entry.end)}</span>}
        </div>
      )}
      <ItemBadge item={item} place={place} />
      <div className="flex min-w-0 flex-1 flex-col gap-0.5">
        <span className="font-medium">{f.itemTitle(item, place)}</span>
        <span className="text-xs text-muted">
          {f.itemLabel(item, place)}{item.duration_minutes ? ` · ${f.duration(item.duration_minutes)}` : ""}
        </span>
        {place?.address && <span className="truncate text-xs text-muted">{place.address}</span>}
        {item.notes && <p className="text-xs text-muted">{item.notes}</p>}
      </div>
    </div>
  );
}

function AgendaGap({ prev, next }: { prev: TimelineEntry; next: TimelineEntry }) {
  const t = useTranslations("timeline");
  const f = useFormat();
  const leg = legBetween(prev.place, next.place);
  const free = prev.end !== null ? next.start! - prev.end : null;
  if (!leg && (free === null || free < 15)) return <div className="ms-[22px] h-2 border-s-2 border-dotted border-line" />;
  const tight = leg !== null && free !== null && free < leg.minutes;
  return (
    <div className="ms-[22px] flex flex-col gap-0.5 border-s-2 border-dotted border-line py-1.5 ps-4 text-xs text-muted">
      {leg && (
        <span className={`flex items-center gap-1 ${tight ? "font-medium text-[#8F3414]" : ""}`}>
          <LegIcon leg={leg} size={13} />
          {f.leg(leg)}{tight ? ` · ${t("tight")}` : ""}
        </span>
      )}
      {free !== null && free >= 15 && <span>{t("freeTime", { duration: f.duration(free) })}</span>}
    </div>
  );
}
