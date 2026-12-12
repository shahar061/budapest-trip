"use client";

import { useMemo, useState } from "react";
import { dayColor } from "@trip/core";
import { TripMapLazy, useMapLayers } from "@/components/trip-map-lazy";
import { dayLabel, tripToday } from "@/lib/days";
import { planDayLegs, useDayLegs } from "@/lib/routes/legs";
import { useTripData } from "@/lib/trip-data";

export function MapScreen() {
  const { tripId, days, items, places, itemsOfDay, placeById, destination } = useTripData();
  const [visible, setVisible] = useState<string[]>(days);
  const [showPool, setShowPool] = useState(true);
  // With one day shown, its legs are drawn as real routes (fetched once, shared with the schedule).
  const single = visible.length === 1 ? visible[0] : null;
  const planKey = single ? JSON.stringify(planDayLegs(itemsOfDay(single), placeById, single, destination.timezone, tripToday(destination.timezone))) : "[]";
  const plans = useMemo(() => JSON.parse(planKey) as ReturnType<typeof planDayLegs>, [planKey]);
  const legs = useDayLegs(tripId, plans);
  const { mapDays, pool } = useMapLayers(days, visible, items, places, showPool, legs);

  const toggle = (d: string) => setVisible((v) => (v.includes(d) ? v.filter((x) => x !== d) : [...v, d]));

  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <header className="flex flex-wrap items-center gap-2 border-b border-line bg-surface px-4 py-3 md:px-5">
        <h1 className="me-2 font-display text-xl font-bold">מפה</h1>
        {days.map((d, i) => {
          const on = visible.includes(d);
          const l = dayLabel(d);
          return (
            <button key={d} type="button" aria-pressed={on} onClick={() => toggle(d)}
              className={`chip h-9 px-3 text-[13px] ${on ? "chip-on" : ""}`}
              style={on ? { background: dayColor(i), boxShadow: `0 4px 10px -3px ${dayColor(i)}99` } : undefined}>
              <span aria-hidden="true" className="size-2.5 rounded-full border-2" style={{ borderColor: on ? "#fff" : dayColor(i) }} />
              יום {i + 1} · {l.weekday} {l.day}
            </button>
          );
        })}
        <button type="button" aria-pressed={showPool} onClick={() => setShowPool((s) => !s)}
          className={`chip h-9 px-3 text-[13px] ${showPool ? "chip-on" : ""}`}>
          <span aria-hidden="true" className="size-2.5 rounded-full border-2 border-current" />
          מהמאגר
        </button>
      </header>
      <div className="relative min-h-[60dvh] flex-1">
        <div className="absolute inset-0">
          <TripMapLazy days={mapDays} pool={pool} fitKey={visible.join(",")} />
        </div>
      </div>
    </div>
  );
}
