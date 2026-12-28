"use client";

import { useTranslations } from "next-intl";
import Link from "next/link";
import { coversNight, type Stay } from "@trip/core";
import { useTripData } from "@/lib/trip-data";
import { useStays } from "@/lib/stays/store";
import { useTripHref } from "@/lib/use-trip-path";
import { cityName, hhmm } from "@/lib/stays/look";

const BED = "M3 19V6M3 15h18v4M21 15v-3a3 3 0 0 0-3-3h-7v6M7 12.5a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z";

function Bed({ className }: { className?: string }) {
  return (
    <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8"
      strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d={BED} />
    </svg>
  );
}

/**
 * Top of a day in the schedule: where the group sleeps tonight (or that nobody booked a bed yet),
 * then this morning's check-outs. Read-only; hotels are edited on the לינה tab.
 */
export function StayDayTop({ day }: { day: string }) {
  const t = useTranslations("schedule");
  const { days, destination } = useTripData();
  const { stays } = useStays();
  const href = useTripHref();
  const isLast = day === days[days.length - 1];
  const tonight = stays.filter((s) => coversNight(s, day));
  const hotel = tonight.find((s) => s.kind === "hotel");
  const outs = stays.filter((s) => s.kind === "hotel" && s.check_out === day);
  const from = outs[0] ? cityName(destination.stops, outs[0].stop_index) : null;
  const to = hotel ? cityName(destination.stops, hotel.stop_index) : null;
  const moving = from && to && from !== to;

  return (
    <div className="flex flex-col gap-2">
      {!isLast && (
        hotel || tonight.length ? (
          <Link href={href("/stays")}
            className="flex items-center gap-2 rounded-xl bg-ink px-3 py-2 text-sm text-white shadow-card hover:bg-rail">
            <Bed className="shrink-0 text-sun" />
            <span className="line-clamp-2 min-w-0 break-words">
              {moving ? `${t("fromTo", { from, to })} · ` : ""}
              {hotel ? t.rich("sleepingAt", { hotel: () => <b dir="auto">{hotel.name}</b> }) : t("nightOnTheWay")}
            </span>
          </Link>
        ) : (
          <Link href={href("/stays")}
            className="flex items-center gap-2 rounded-xl border border-dashed border-[#E9A58C] px-3 py-2 text-sm text-[#8F3414] hover:bg-[#FDEDE7]">
            <Bed className="shrink-0" />
            <span>{t("noStay")}</span>
          </Link>
        )
      )}
      {outs.map((s) => <Marker key={s.id} stay={s} what="out" />)}
    </div>
  );
}

/** Bottom of a day: check-ins, after the day's plan. */
export function StayDayBottom({ day }: { day: string }) {
  const { stays } = useStays();
  const ins = stays.filter((s) => s.kind === "hotel" && s.check_in === day);
  if (!ins.length) return null;
  return <div className="flex flex-col gap-2">{ins.map((s) => <Marker key={s.id} stay={s} what="in" />)}</div>;
}

function Marker({ stay: s, what }: { stay: Stay; what: "in" | "out" }) {
  const tc = useTranslations("common");
  const href = useTripHref();
  const time = hhmm(what === "in" ? s.check_in_time : s.check_out_time);
  return (
    <Link href={href("/stays")}
      className="flex items-center gap-3 rounded-xl bg-accent-tint px-3 py-2.5 text-sm font-medium text-accent-ink hover:brightness-95">
      <span className="w-11 shrink-0 tabular-nums">{time ?? "--:--"}</span>
      <span className="line-clamp-2 min-w-0 break-words">{what === "in" ? tc("checkIn") : tc("checkOut")} · <span dir="auto">{s.name}</span></span>
    </Link>
  );
}
