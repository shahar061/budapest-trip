"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";
import { PLACE_SOURCES, dayColor, type Place, type PlaceCategory, type PlaceSource } from "@trip/core";
import { AddPlaceDialog } from "@/components/add-place-dialog";
import { CategoryIcon } from "@/components/category-icon";
import { DayPicker } from "@/components/day-picker";
import { Chevron, Select } from "@/components/pick-menu";
import { useTripData } from "@/lib/trip-data";
import { useFormat } from "@/lib/trip-format";

const CATEGORIES = ["food", "baths", "sight", "market", "shopping", "nightlife", "other"] as const satisfies readonly PlaceCategory[];
const CORAL = "#C2183E";
const field = "h-11 rounded-2xl border border-line bg-surface px-4 text-[15px]";

/** Computers: the places still without a day first, then each day's, with the imports (`imports`) beside them. */
export function PlacesByDay({ imports }: { imports: React.ReactNode }) {
  const t = useTranslations("pool");
  const tl = useTranslations("labels");
  const ts = useTranslations("schedule");
  const f = useFormat();
  const { places, items, days, itemsOfDay, placeById } = useTripData();
  const [category, setCategory] = useState("");
  const [source, setSource] = useState("");
  const [query, setQuery] = useState("");
  const [adding, setAdding] = useState(false);

  const wanted = query.trim().toLocaleLowerCase();
  const fits = (p: Place) =>
    (!category || p.category === category) && (!source || p.source === source) && (!wanted || p.name.toLocaleLowerCase().includes(wanted));
  const planned = new Set(items.map((i) => i.place_id));
  const free = places.filter((p) => !planned.has(p.id) && fits(p));
  const byDay = days
    .map((day, i) => {
      const ids = [...new Set(itemsOfDay(day).flatMap((item) => item.place_id ?? []))];
      return { day, color: dayColor(i), list: ids.flatMap((id) => placeById.get(id) ?? []).filter(fits) };
    })
    .filter((d) => d.list.length > 0);

  return (
    <div className="flex items-start gap-5 px-5 pb-8 lg:gap-8 lg:px-7">
      <div className="min-w-0 flex-1 pt-6">
        <div className="flex flex-wrap items-center gap-2.5">
          <input type="search" value={query} onChange={(e) => setQuery(e.target.value)} aria-label={ts("searchPlaces")} placeholder={ts("searchPlaces")}
            className={`${field} min-w-40 flex-1 placeholder:text-muted lg:max-w-72`} />
          <Select label={t("filterCategory")} value={category} onChange={setCategory} className={field}
            options={[{ value: "", label: t("anyKind") }, ...CATEGORIES.map((c) => ({ value: c, label: tl(`category.${c}`) }))]} />
          <Select label={t("filterSource")} value={source} onChange={setSource} className={field}
            options={[{ value: "", label: t("anySource") }, ...(Object.keys(PLACE_SOURCES) as PlaceSource[]).map((s) => ({ value: s, label: tl(`source.${s}`) }))]} />
          <button type="button" onClick={() => setAdding(true)} className="btn btn-primary ms-auto h-11 rounded-full px-5 text-[15px]">{t("add")}</button>
        </div>

        {free.length > 0 && (
          <section className="pt-7">
            <Heading color={CORAL}>{ts("notPlanned")}</Heading>
            <ul className="lg:grid lg:grid-cols-2 lg:gap-x-8">{free.map((p) => <PlaceRow key={p.id} place={p} color={CORAL} />)}</ul>
          </section>
        )}
        {byDay.length > 0 && (
          <div className="pt-7 lg:columns-2 lg:gap-8">
            {byDay.map(({ day, color, list }) => (
              <section key={day} className="break-inside-avoid pb-7">
                <Heading color={color}>{f.longWeekday(day)} {f.dayLabel(day).day}</Heading>
                <ul>{list.map((p) => <PlaceRow key={p.id} place={p} color={color} planned />)}</ul>
              </section>
            ))}
          </div>
        )}
        {free.length + byDay.length === 0 && <p className="py-14 text-center text-muted">{t("noMatch")}</p>}
      </div>

      <aside className="sticky top-4 z-10 -mt-[60px] max-h-[calc(100dvh-32px)] w-[260px] shrink-0 overflow-y-auto rounded-[20px] shadow-float lg:w-[384px]">
        {imports}
      </aside>

      <AddPlaceDialog open={adding} onClose={() => setAdding(false)} />
    </div>
  );
}

function Heading({ color, children }: { color: string; children: React.ReactNode }) {
  return <h2 className="border-b-[3px] pb-2 font-title text-[26px] leading-tight font-bold" style={{ color, borderColor: color }}>{children}</h2>;
}

function PlaceRow({ place: p, color, planned = false }: { place: Place; color: string; planned?: boolean }) {
  const t = useTranslations("pool");
  const tl = useTranslations("labels");
  const { addPlaceToDay } = useTripData();
  const facts = [tl(`category.${p.category}`), p.opening_hours?.text, p.price].filter(Boolean).join(", ");
  return (
    <li className="flex break-inside-avoid items-start gap-3 border-b border-ink/10 py-2.5">
      <span className="flex h-6 shrink-0 items-center" style={{ color }}><CategoryIcon icon={p.category} size={22} /></span>
      <div className="min-w-0 flex-1">
        <h3 className="text-base leading-6 font-medium break-words"><bdi>{p.name}</bdi></h3>
        <p className="text-sm text-muted">
          {facts}
          {p.url && <>{", "}<a href={p.url} target="_blank" rel="noreferrer" className="font-medium text-accent-ink underline underline-offset-2">{t("link")}</a></>}
        </p>
        {p.address && <p className="truncate text-sm text-muted"><bdi>{p.address}</bdi></p>}
        {p.notes && <p className="line-clamp-2 text-sm"><bdi>{p.notes}</bdi></p>}
      </div>
      <DayPicker label={t("assign", { name: p.name })} onPick={(day) => addPlaceToDay(p.id, day)}
        className={`flex h-11 shrink-0 items-center gap-1.5 rounded-2xl text-[15px] font-bold transition-colors ${
          planned ? "w-11 justify-center text-muted hover:bg-lavender hover:text-ink aria-expanded:bg-lavender" : "bg-coral-tint px-3.5 text-[#C2183E] hover:brightness-95"}`}>
        {planned ? (
          <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"
            strokeLinecap="round"><path d="M12 5v14M5 12h14" /></svg>
        ) : <>{t("pickDay")}<Chevron /></>}
      </DayPicker>
    </li>
  );
}
