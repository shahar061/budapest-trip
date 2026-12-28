"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useMemo, useState } from "react";
import { dayColor } from "@trip/core";
import { TripMapLazy, useMapHomes, useMapLayers } from "@/components/trip-map-lazy";
import { useStays } from "@/lib/stays/store";
import { tripToday } from "@/lib/days";
import { planDayLegs, useDayLegs } from "@/lib/routes/legs";
import { useTripData } from "@/lib/trip-data";

export function MapScreen() {
  const t = useTranslations("map");
  const f = useFormat();
  const ts = useTranslations("schedule");
  const { tripId, days, items, places, itemsOfDay, placeById, destination } = useTripData();
  const [visible, setVisible] = useState<string[]>(days);
  const [showPool, setShowPool] = useState(true);
  const [showHomes, setShowHomes] = useState(true);
  // With one day shown, its legs are drawn as real routes (fetched once, shared with the schedule).
  const single = visible.length === 1 ? visible[0] : null;
  const planKey = single ? JSON.stringify(planDayLegs(itemsOfDay(single), placeById, single, destination.timezone, tripToday(destination.timezone))) : "[]";
  const plans = useMemo(() => JSON.parse(planKey) as ReturnType<typeof planDayLegs>, [planKey]);
  const legs = useDayLegs(tripId, plans);
  const { mapDays, pool } = useMapLayers(days, visible, items, places, showPool, legs);
  const allHomes = useMapHomes(useStays().stays, visible);

  const toggle = (d: string) => setVisible((v) => (v.includes(d) ? v.filter((x) => x !== d) : [...v, d]));

  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <header className="flex flex-wrap items-center gap-2 border-b border-line bg-surface px-4 py-3 md:px-5 lg:px-7">
        <h1 className="me-2 font-display text-xl font-bold md:hidden">{t("title")}</h1>
        {days.map((d, i) => {
          const on = visible.includes(d);
          return (
            <button key={d} type="button" aria-pressed={on} onClick={() => toggle(d)}
              className={`chip h-9 px-3 text-[13px] ${on ? "chip-on" : ""}`}
              style={on ? { background: dayColor(i), boxShadow: `0 4px 10px -3px ${dayColor(i)}99` } : undefined}>
              <span aria-hidden="true" className="size-2.5 rounded-full border-2" style={{ borderColor: on ? "#fff" : dayColor(i) }} />
              {f.numberedDay(d, i, f.dayLabel(d).day)}
            </button>
          );
        })}
        <button type="button" aria-pressed={showPool} onClick={() => setShowPool((s) => !s)}
          className={`chip h-9 px-3 text-[13px] ${showPool ? "chip-on" : ""}`}>
          <span aria-hidden="true" className="size-2.5 rounded-full border-2 border-current" />
          {ts("fromPool")}
        </button>
        {allHomes.length > 0 && (
          <button type="button" aria-pressed={showHomes} onClick={() => setShowHomes((s) => !s)}
            className={`chip h-9 px-3 text-[13px] ${showHomes ? "chip-on" : ""}`}>
            <span aria-hidden="true" className="size-2.5 rounded-[3px] border-2 border-current" />
            {t("hotels")}
          </button>
        )}
      </header>
      <div className="relative min-h-[60dvh] flex-1">
        <div className="absolute inset-0">
          <TripMapLazy days={mapDays} pool={pool} homes={showHomes ? allHomes : undefined} fitKey={visible.join(",")} />
        </div>
      </div>
    </div>
  );
}
