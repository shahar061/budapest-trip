"use client";

import { useState } from "react";
import { dayColor } from "@trip/core";
import { TripMapLazy, useMapLayers } from "@/components/trip-map-lazy";
import { dayLabel } from "@/lib/days";
import { useTripData } from "@/lib/trip-data";

export function MapScreen() {
  const { days, items, places } = useTripData();
  const [visible, setVisible] = useState<string[]>(days);
  const [showPool, setShowPool] = useState(true);
  const { mapDays, pool } = useMapLayers(days, visible, items, places, showPool);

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
              className="flex h-9 items-center gap-1.5 rounded-full border px-3 text-[13px]"
              style={on ? { background: dayColor(i), borderColor: dayColor(i), color: "#fff" } : { borderColor: "#DDE3EA", color: "#55627A" }}>
              <span aria-hidden="true" className="size-2.5 rounded-full border-2" style={{ borderColor: on ? "#fff" : dayColor(i) }} />
              יום {i + 1} · {l.weekday} {l.day}
            </button>
          );
        })}
        <button type="button" aria-pressed={showPool} onClick={() => setShowPool((s) => !s)}
          className={`flex h-9 items-center gap-1.5 rounded-full border px-3 text-[13px] ${showPool ? "border-ink bg-ink text-white" : "border-line text-muted"}`}>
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
