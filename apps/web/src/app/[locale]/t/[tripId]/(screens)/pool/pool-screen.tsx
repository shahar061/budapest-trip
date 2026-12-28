"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import Link from "next/link";
import { useTripHref } from "@/lib/use-trip-path";
import { useMemo, useState } from "react";
import { PLACE_SOURCES, dayColor, type PlaceCategory, type PlaceSource } from "@trip/core";
import { AddPlaceDialog } from "@/components/add-place-dialog";
import { PlaceSummary } from "@/components/place-card";
import { useTripData } from "@/lib/trip-data";
import { useIsDesktop } from "@/lib/use-is-desktop";
import { PlacesByDay } from "./places-by-day";

const FILTER_CATEGORIES = ["food", "baths", "sight", "market", "shopping", "nightlife"] as const;

const chip = (on: boolean) =>
  `chip h-9 shrink-0 px-3 text-[13px] ${on ? "chip-on" : ""}`;

/** The trip's places. On a computer the imports (`imports`) sit beside them; a phone has its own import screen. */
export function PoolScreen({ imports }: { imports: React.ReactNode }) {
  // The phone's list is in the first paint, hidden on wide screens until this is known.
  return useIsDesktop() ? <PlacesByDay imports={imports} /> : <PlaceList />;
}

function PlaceList() {
  const t = useTranslations("pool");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const f = useFormat();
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
    <div className="md:hidden">
      <header className="flex flex-col gap-3 border-b border-line bg-surface px-4 py-3">
        <div className="flex flex-wrap items-center justify-between gap-x-3 gap-y-2">
          <h1 className="font-display text-xl font-bold">{t("title")} <span className="text-sm font-normal text-muted">({places.length})</span></h1>
          <div className="flex flex-wrap gap-2">
            <Link href={href("/pool/import")} className="btn btn-outline h-10 px-3 text-sm">
              {t("import")}
            </Link>
            <button type="button" onClick={() => setAdding(true)} className="btn btn-primary h-10 px-4 text-sm">
              {t("add")}
            </button>
          </div>
        </div>
        <div role="group" aria-label={t("filterCategory")} className="flex gap-1.5 overflow-x-auto">
          <button type="button" aria-pressed={!category} onClick={() => setCategory(null)} className={chip(!category)}>{tc("all")}</button>
          {FILTER_CATEGORIES.map((c) => (
            <button key={c} type="button" aria-pressed={category === c} onClick={() => setCategory(category === c ? null : c)} className={chip(category === c)}>
              {tl(`category.${c}`)}
            </button>
          ))}
        </div>
        <div role="group" aria-label={t("filterSource")} className="flex items-center gap-1.5 overflow-x-auto">
          <span className="text-xs text-muted">{t("source")}</span>
          <button type="button" aria-pressed={!source} onClick={() => setSource(null)} className={chip(!source)}>{tc("all")}</button>
          {(Object.keys(PLACE_SOURCES) as PlaceSource[]).map((s) => (
            <button key={s} type="button" aria-pressed={source === s} onClick={() => setSource(source === s ? null : s)} className={chip(source === s)}>
              {tl(`source.${s}`)}
            </button>
          ))}
        </div>
      </header>

      <section className="grid gap-3 p-4 sm:grid-cols-2">
        {shown.length === 0 && <p className="col-span-full py-10 text-center text-muted">{t("noMatch")}</p>}
        {shown.map((p) => {
          const on = scheduledOn.get(p.id) ?? [];
          return (
            <article key={p.id} className="flex flex-col overflow-hidden rounded-2xl border border-line bg-surface shadow-card">
              <div className="flex-1 p-4 pb-3"><PlaceSummary place={p} /></div>
              <div className="flex flex-wrap items-center gap-2 px-4 pb-4">
                {on.map((idx) => (
                  <span key={idx} className="rounded-full px-2 py-0.5 text-[11px] font-bold text-white" style={{ background: dayColor(idx) }}>
                    {t("onDay", { number: idx + 1 })}
                  </span>
                ))}
                <label className="ms-auto flex items-center gap-1.5 text-xs text-muted">
                  <span className="sr-only">{t("assign", { name: p.name })}</span>
                  <select value="" onChange={(e) => e.target.value && addPlaceToDay(p.id, e.target.value)}
                    className="h-9 rounded-lg border border-line bg-surface px-2 text-[13px] text-ink">
                    <option value="">{t("assignTo")}</option>
                    {days.map((d, i) => <option key={d} value={d}>{f.numberedDay(d, i)}</option>)}
                  </select>
                </label>
              </div>
            </article>
          );
        })}
      </section>

      <AddPlaceDialog open={adding} onClose={() => setAdding(false)} />
    </div>
  );
}
