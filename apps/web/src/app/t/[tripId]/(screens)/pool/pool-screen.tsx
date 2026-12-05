"use client";

import Link from "next/link";
import { useTripHref } from "@/lib/use-trip-path";
import { useMemo, useState } from "react";
import { PLACE_CATEGORIES, PLACE_SOURCES, dayColor, type PlaceCategory, type PlaceSource } from "@trip/core";
import { AddPlaceDialog } from "@/components/add-place-dialog";
import { PlaceSummary } from "@/components/place-card";
import { dayLabel } from "@/lib/days";
import { useTripData } from "@/lib/trip-data";

const FILTER_CATEGORIES = ["food", "baths", "sight", "market", "shopping", "nightlife"] as const;

const chip = (on: boolean) =>
  `h-9 shrink-0 rounded-full border px-3 text-[13px] ${on ? "border-teal bg-teal font-bold text-white" : "border-line bg-surface text-muted"}`;

export function PoolScreen() {
  const href = useTripHref();
  const { places, items, days, addPlaceToDay } = useTripData();
  const [category, setCategory] = useState<PlaceCategory | null>(null);
  const [source, setSource] = useState<PlaceSource | null>(null);
  const [adding, setAdding] = useState(false);

  /** place id → indexes of the days it is scheduled on. */
  const scheduledOn = useMemo(() => {
    const m = new Map<string, number[]>();
    for (const i of items) {
      if (!i.place_id) continue;
      const idx = days.indexOf(i.day);
      if (idx >= 0) m.set(i.place_id, [...(m.get(i.place_id) ?? []), idx]);
    }
    return m;
  }, [items, days]);

  const shown = places.filter((p) => (!category || p.category === category) && (!source || p.source === source));

  return (
    <>
      <header className="flex flex-col gap-3 border-b border-line bg-surface px-4 py-3 md:px-5">
        <div className="flex items-center justify-between gap-3">
          <h1 className="font-display text-xl font-bold">מאגר מקומות <span className="text-sm font-normal text-muted">({places.length})</span></h1>
          <div className="flex gap-2">
            {/* Phones get the simplified import screen; desktop has the full video inbox in the rail. */}
            <Link href={href("/pool/import")} className="flex h-10 items-center rounded-xl border border-teal px-3 text-sm font-bold text-teal md:hidden">
              ייבוא מסרטון
            </Link>
            <Link href={href("/videos")} className="hidden h-10 items-center rounded-xl border border-teal px-3 text-sm font-bold text-teal md:flex">
              ייבוא מסרטון
            </Link>
            <button type="button" onClick={() => setAdding(true)} className="h-10 rounded-xl bg-teal px-4 text-sm font-bold text-white">
              + הוספת מקום
            </button>
          </div>
        </div>
        <div role="group" aria-label="סינון לפי קטגוריה" className="flex gap-1.5 overflow-x-auto">
          <button type="button" aria-pressed={!category} onClick={() => setCategory(null)} className={chip(!category)}>הכול</button>
          {FILTER_CATEGORIES.map((c) => (
            <button key={c} type="button" aria-pressed={category === c} onClick={() => setCategory(category === c ? null : c)} className={chip(category === c)}>
              {PLACE_CATEGORIES[c]}
            </button>
          ))}
        </div>
        <div role="group" aria-label="סינון לפי מקור" className="flex items-center gap-1.5 overflow-x-auto">
          <span className="text-xs text-muted">מקור:</span>
          <button type="button" aria-pressed={!source} onClick={() => setSource(null)} className={chip(!source)}>הכול</button>
          {(Object.keys(PLACE_SOURCES) as PlaceSource[]).map((s) => (
            <button key={s} type="button" aria-pressed={source === s} onClick={() => setSource(source === s ? null : s)} className={chip(source === s)}>
              {PLACE_SOURCES[s]}
            </button>
          ))}
        </div>
      </header>

      <section className="grid gap-3 p-4 sm:grid-cols-2 md:p-5 xl:grid-cols-3">
        {shown.length === 0 && <p className="col-span-full py-10 text-center text-muted">אין מקומות שמתאימים לסינון.</p>}
        {shown.map((p) => {
          const on = scheduledOn.get(p.id) ?? [];
          return (
            <article key={p.id} className="flex flex-col justify-between gap-3 rounded-2xl border border-line bg-surface p-4">
              <PlaceSummary place={p} />
              <div className="flex flex-wrap items-center gap-2">
                {on.map((idx) => (
                  <span key={idx} className="rounded-full px-2 py-0.5 text-[11px] font-bold text-white" style={{ background: dayColor(idx) }}>
                    ביום {idx + 1}
                  </span>
                ))}
                <label className="ms-auto flex items-center gap-1.5 text-xs text-muted">
                  <span className="sr-only">שיבוץ של {p.name} ליום</span>
                  <select value="" onChange={(e) => e.target.value && addPlaceToDay(p.id, e.target.value)}
                    className="h-9 rounded-lg border border-line bg-surface px-2 text-[13px] text-ink">
                    <option value="">שיבוץ ליום…</option>
                    {days.map((d, i) => {
                      const l = dayLabel(d);
                      return <option key={d} value={d}>יום {i + 1} · {l.weekday} {l.full}</option>;
                    })}
                  </select>
                </label>
              </div>
            </article>
          );
        })}
      </section>

      <AddPlaceDialog open={adding} onClose={() => setAdding(false)} />
    </>
  );
}
