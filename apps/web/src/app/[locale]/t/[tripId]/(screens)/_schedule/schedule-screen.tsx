"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { Fragment, useMemo, useState, useSyncExternalStore } from "react";
import Link from "next/link";
import { useTripHref } from "@/lib/use-trip-path";
import {
  DndContext, DragOverlay, KeyboardSensor, PointerSensor, TouchSensor, closestCenter,
  useDraggable, useDroppable, useSensor, useSensors, type DragEndEvent, type DragStartEvent,
} from "@dnd-kit/core";
import { SortableContext, arrayMove, sortableKeyboardCoordinates, verticalListSortingStrategy } from "@dnd-kit/sortable";
import { dayColor, sortOrderBetween, type ItineraryItem, type Place, type PlaceCategory } from "@trip/core";
import { TripSwitcher } from "@/components/trip-switcher";
import { AddPlaceDialog } from "@/components/add-place-dialog";
import { PlaceSummary } from "@/components/place-card";
import { TripMapLazy, useMapHomes, useMapLayers } from "@/components/trip-map-lazy";
import { useStays } from "@/lib/stays/store";
import { tripDateRange, tripMinutesNow, tripToday } from "@/lib/days";
import { useTripData } from "@/lib/trip-data";
import { CustomItemForm } from "./custom-item-form";
import { StayDayBottom, StayDayTop } from "./stay-band";
import { SortableItemRow } from "./item-row";
import { LegRow } from "./leg-row";
import { planDayLegs, useDayLegs } from "@/lib/routes/legs";

type DayLegs = ReturnType<typeof useDayLegs>;

const POOL_PREFIX = "pool:";
const TAB_PREFIX = "tab:";
const DAY_LIST = "day-list";

export function ScheduleScreen() {
  const t = useTranslations("schedule");
  const f = useFormat();
  const href = useTripHref();
  const data = useTripData();
  const { days, tripName, places, items, itemsOfDay, placeById, updateItem, addPlaceToDay } = data;
  const today = tripToday(data.destination.timezone);
  const [day, setDay] = useState(days.includes(today) ? today : days[0]);
  const [dragging, setDragging] = useState<{ place?: Place; item?: ItineraryItem } | null>(null);
  const desktop = useIsDesktop();
  const dayIdx = days.indexOf(day);
  const list = itemsOfDay(day);

  const visible = useMemo(() => [day], [day]);
  const planKey = JSON.stringify(planDayLegs(list, placeById, day, data.destination.timezone, today));
  const plans = useMemo(() => JSON.parse(planKey) as ReturnType<typeof planDayLegs>, [planKey]);
  const legs = useDayLegs(data.tripId, plans);
  // Legs are hidden while a row is dragged: they belong between the rows as they are now.
  const shownLegs: DayLegs = dragging ? EMPTY_LEGS : legs;
  const { mapDays, pool } = useMapLayers(days, visible, items, places, true, legs);
  const homes = useMapHomes(useStays().stays, visible);

  const sensors = useSensors(
    useSensor(PointerSensor, { activationConstraint: { distance: 5 } }),
    useSensor(TouchSensor, { activationConstraint: { delay: 200, tolerance: 6 } }),
    useSensor(KeyboardSensor, { coordinateGetter: sortableKeyboardCoordinates }),
  );

  function onDragStart(e: DragStartEvent) {
    const id = String(e.active.id);
    if (id.startsWith(POOL_PREFIX)) setDragging({ place: placeById.get(id.slice(POOL_PREFIX.length)) });
    else setDragging({ item: items.find((i) => i.id === id) });
  }

  function onDragEnd(e: DragEndEvent) {
    setDragging(null);
    const { active, over } = e;
    if (!over) return;
    const activeId = String(active.id);
    const overId = String(over.id);

    // Dropped on a day tab: append to that day.
    if (overId.startsWith(TAB_PREFIX)) {
      const target = overId.slice(TAB_PREFIX.length);
      const end = itemsOfDay(target).at(-1)?.sort_order;
      const order = sortOrderBetween(end, undefined);
      if (activeId.startsWith(POOL_PREFIX)) addPlaceToDay(activeId.slice(POOL_PREFIX.length), target, order);
      else updateItem(activeId, { day: target, sort_order: order });
      return;
    }

    if (activeId.startsWith(POOL_PREFIX)) {
      // From the pool into the day: before the row it was dropped on, or at the end.
      const at = overId === DAY_LIST ? list.length : list.findIndex((i) => i.id === overId);
      if (at < 0) return;
      const order = sortOrderBetween(list[at - 1]?.sort_order, list[at]?.sort_order);
      addPlaceToDay(activeId.slice(POOL_PREFIX.length), day, order);
      return;
    }

    // Reorder inside the day: only the moved row gets a new sort_order.
    const from = list.findIndex((i) => i.id === activeId);
    const to = overId === DAY_LIST ? list.length - 1 : list.findIndex((i) => i.id === overId);
    if (from < 0 || to < 0 || from === to) return;
    const moved = arrayMove(list, from, to);
    updateItem(activeId, { sort_order: sortOrderBetween(moved[to - 1]?.sort_order, moved[to + 1]?.sort_order) });
  }

  return (
    <DndContext sensors={sensors} collisionDetection={closestCenter} onDragStart={onDragStart} onDragEnd={onDragEnd}
      onDragCancel={() => setDragging(null)}>
      <header className="flex flex-wrap items-center gap-x-5 gap-y-3 border-b border-line bg-surface px-4 py-3 md:px-5">
        <div className="flex flex-col">
          <h1 className="font-display text-xl font-bold"><TripSwitcher name={tripName} variant="title" /></h1>
          <span className="text-xs text-muted tabular-nums">
            {tripDateRange(days[0], days[days.length - 1])} · {f.days(days.length)}
          </span>
        </div>
        <div role="tablist" aria-label={t("tripDays")} className="flex gap-1.5 overflow-x-auto">
          {days.map((d, i) => <DayTab key={d} day={d} index={i} selected={d === day} onSelect={() => setDay(d)} />)}
        </div>
        {/* The phone tab bar has no room for the timeline, so it is reached from here. */}
        <Link href={href("/timeline")} className="btn btn-outline ms-auto h-9 px-3 text-sm md:hidden">
          {t("timeline")}
        </Link>
      </header>

      {/* Desktop: day list | map | pool panel. Only one layout is mounted so sortable ids stay unique. */}
      {desktop ? (
      <div className="grid min-h-0 flex-1 grid-cols-[minmax(300px,360px)_1fr] lg:grid-cols-[minmax(300px,360px)_1fr_280px]">
        <section aria-label={t("dayPlan")} className="flex min-h-0 flex-col gap-3 overflow-y-auto border-e border-line bg-surface p-4">
          <DayHeading day={day} index={dayIdx} count={list.length} />
          <StayDayTop day={day} />
          <DayList list={list} color={dayColor(dayIdx)} legs={shownLegs} />
          <StayDayBottom day={day} />
          <CustomItemForm day={day} />
        </section>
        <div className="relative min-h-[480px]">
          <div className="absolute inset-0">
            <TripMapLazy days={mapDays} pool={pool} homes={homes} fitKey={day} />
          </div>
        </div>
        <PoolPanel />
      </div>
      ) : (
        <MobileAgenda day={day} index={dayIdx} list={list} isToday={day === today} legs={shownLegs} />
      )}

      <DragOverlay dropAnimation={null}>
        {dragging?.place && (
          <div className="w-64 rounded-xl border border-teal bg-surface p-3 shadow-lg"><PlaceSummary place={dragging.place} compact /></div>
        )}
        {dragging?.item && (
          <div className="w-72 rounded-xl border border-teal bg-surface p-3 font-medium shadow-lg">
            {f.itemTitle(dragging.item, dragging.item.place_id ? placeById.get(dragging.item.place_id) : undefined)}
          </div>
        )}
      </DragOverlay>
    </DndContext>
  );
}

function DayTab({ day, index, selected, onSelect }: { day: string; index: number; selected: boolean; onSelect: () => void }) {
  const f = useFormat();
  const { setNodeRef, isOver } = useDroppable({ id: `${TAB_PREFIX}${day}` });
  const l = f.dayLabel(day);
  const color = dayColor(index);
  return (
    <button ref={setNodeRef} type="button" role="tab" aria-selected={selected} onClick={onSelect}
      className={`chip h-10 shrink-0 rounded-xl px-3.5 text-[13px] ${isOver ? "ring-2 ring-sun" : ""} ${
        selected ? "chip-on" : ""}`}
      style={selected ? { background: color, borderColor: color, boxShadow: `0 6px 14px -4px ${color}99` } : undefined}>
      {l.weekday} {l.day}
    </button>
  );
}

function DayHeading({ day, index, count }: { day: string; index: number; count: number }) {
  const f = useFormat();
  return (
    <div className="flex items-center gap-2">
      <span aria-hidden="true" className="size-3 rounded-full" style={{ background: dayColor(index) }} />
      <h2 className="font-display text-lg font-bold">{f.numberedDay(day, index)}</h2>
      <span className="text-xs text-muted">{f.items(count)}</span>
    </div>
  );
}

const EMPTY_LEGS: DayLegs = new Map();

/** The leg row that arrives at this item, if it has one. */
function LegBefore({ legs, itemId, color }: { legs: DayLegs; itemId: string; color: string }) {
  const { updateItem } = useTripData();
  const l = legs.get(itemId);
  if (!l) return null;
  return <LegRow plan={l.plan} url={l.url} state={l.state} color={color} onMode={(m) => updateItem(itemId, { travel_mode: m })} />;
}

function DayList({ list, color, legs }: { list: ItineraryItem[]; color: string; legs: DayLegs }) {
  const t = useTranslations("schedule");
  const { placeById, updateItem, deleteItem } = useTripData();
  const { setNodeRef, isOver } = useDroppable({ id: DAY_LIST });
  const nums = stopNumbers(list);
  return (
    <SortableContext items={list.map((i) => i.id)} strategy={verticalListSortingStrategy}>
      <ol ref={setNodeRef} className={`flex min-h-24 flex-col gap-2 rounded-xl p-0.5 ${isOver ? "bg-teal-tint" : ""}`}>
        {list.length === 0 && (
          <li className="list-none rounded-xl border border-dashed border-line p-6 text-center text-sm text-muted">
            {t("dropHere")}
          </li>
        )}
        {list.map((item) => {
          return (
            <Fragment key={item.id}>
              <LegBefore legs={legs} itemId={item.id} color={color} />
              <SortableItemRow item={item} n={nums.get(item.id) ?? 0} color={color}
                place={item.place_id ? placeById.get(item.place_id) : undefined}
                onUpdate={(patch) => updateItem(item.id, patch)} onDelete={() => deleteItem(item.id)} />
            </Fragment>
          );
        })}
      </ol>
    </SortableContext>
  );
}

const PANEL_CATEGORIES = ["food", "baths", "sight", "market", "shopping", "nightlife"] as const;

function PoolPanel() {
  const t = useTranslations("schedule");
  const tl = useTranslations("labels");
  const { places, items } = useTripData();
  const [cat, setCat] = useState<PlaceCategory | null>(null);
  const [adding, setAdding] = useState(false);
  const scheduled = useMemo(() => new Set(items.map((i) => i.place_id)), [items]);
  const shown = places.filter((p) => !scheduled.has(p.id) && (!cat || p.category === cat));
  return (
    <aside aria-label={t("fromPool")} className="hidden min-h-0 flex-col gap-3 overflow-y-auto border-s border-line bg-surface p-4 lg:flex">
      <div className="flex items-center justify-between">
        <h2 className="font-display text-lg font-bold">{t("fromPool")}</h2>
        <button type="button" onClick={() => setAdding(true)} className="link-action px-2 py-1 text-sm">{t("addPlace")}</button>
      </div>
      <div className="flex flex-wrap gap-1">
        {PANEL_CATEGORIES.map((c) => (
          <button key={c} type="button" aria-pressed={cat === c} onClick={() => setCat(cat === c ? null : c)}
            className={`chip h-7 px-2.5 text-xs ${cat === c ? "chip-on" : ""}`}>
            {tl(`category.${c}`)}
          </button>
        ))}
      </div>
      <p className="text-xs text-muted">{t("dragHint")}</p>
      <ul className="flex flex-col gap-2">
        {shown.map((p) => <PoolCard key={p.id} place={p} />)}
        {shown.length === 0 && <li className="text-center text-sm text-muted">{t("noFreePlaces")}</li>}
      </ul>
      <AddPlaceDialog open={adding} onClose={() => setAdding(false)} />
    </aside>
  );
}

function PoolCard({ place }: { place: Place }) {
  const { attributes, listeners, setNodeRef, isDragging } = useDraggable({ id: `${POOL_PREFIX}${place.id}`, data: { type: "pool" } });
  return (
    <li ref={setNodeRef} {...attributes} {...listeners}
      className={`cursor-grab touch-none rounded-xl border border-line bg-surface p-3 shadow-card transition hover:-translate-y-px hover:border-teal hover:shadow-float ${isDragging ? "opacity-40" : ""}`}>
      <PlaceSummary place={place} compact />
    </li>
  );
}

function MobileAgenda({ day, index, list, isToday, legs }: { day: string; index: number; list: ItineraryItem[]; isToday: boolean; legs: DayLegs }) {
  const t = useTranslations("schedule");
  const f = useFormat();
  const { placeById, updateItem, deleteItem, destination } = useTripData();
  const [sheet, setSheet] = useState<null | "menu" | "pool" | "custom" | "new-place">(null);
  const color = dayColor(index);

  const next = useMemo(() => {
    if (!isToday) return null;
    const now = tripMinutesNow(destination.timezone);
    return list.find((i) => i.start_time && toMinutes(i.start_time) >= now) ?? null;
  }, [isToday, list, destination.timezone]);

  const nums = stopNumbers(list);
  return (
    <div className="flex flex-col gap-3 p-4">
      <DayHeading day={day} index={index} count={list.length} />
      {next && (
        <div className="rounded-2xl p-4 text-white" style={{ background: color }}>
          <span className="text-xs opacity-80">{t("upNext")} · {next.start_time?.slice(0, 5)}</span>
          <p className="font-display text-lg font-bold">{f.itemTitle(next, next.place_id ? placeById.get(next.place_id) : undefined)}</p>
          {next.duration_minutes && <span className="text-xs opacity-80">{f.duration(next.duration_minutes)}</span>}
        </div>
      )}
      <StayDayTop day={day} />
      <SortableContext items={list.map((i) => i.id)} strategy={verticalListSortingStrategy}>
        <ol className="flex flex-col gap-2">
          {list.length === 0 && (
            <li className="list-none rounded-xl border border-dashed border-line p-6 text-center text-sm text-muted">
              {t("emptyDay")}
            </li>
          )}
          {list.map((item) => {
            return (
              <Fragment key={item.id}>
                <LegBefore legs={legs} itemId={item.id} color={color} />
                <SortableItemRow item={item} n={nums.get(item.id) ?? 0} color={color}
                  place={item.place_id ? placeById.get(item.place_id) : undefined}
                  onUpdate={(patch) => updateItem(item.id, patch)} onDelete={() => deleteItem(item.id)} />
              </Fragment>
            );
          })}
        </ol>
      </SortableContext>
      <StayDayBottom day={day} />

      <button type="button" onClick={() => setSheet("menu")} aria-label={t("addToDay")}
        className="fixed bottom-[calc(84px+env(safe-area-inset-bottom))] start-4 z-30 btn btn-primary size-14 rounded-full text-3xl font-normal">
        +
      </button>

      {sheet && sheet !== "new-place" && (
        <div className="fixed inset-0 z-40 flex items-end bg-ink/40" onClick={() => setSheet(null)}>
          <div role="dialog" aria-label={t("addToDay")} onClick={(e) => e.stopPropagation()}
            className="flex max-h-[80dvh] w-full flex-col gap-3 overflow-y-auto rounded-t-2xl bg-surface p-4 pb-[calc(16px+env(safe-area-inset-bottom))]">
            {sheet === "menu" && (
              <>
                <button type="button" onClick={() => setSheet("pool")} className="btn btn-soft h-12 justify-start ps-4">{t("addFromPool")}</button>
                <button type="button" onClick={() => setSheet("new-place")} className="btn btn-soft h-12 justify-start ps-4">{t("addNewPlace")}</button>
                <button type="button" onClick={() => setSheet("custom")} className="btn btn-soft h-12 justify-start ps-4">{t("addCustom")}</button>
              </>
            )}
            {sheet === "pool" && <PoolPicker day={day} onDone={() => setSheet(null)} />}
            {sheet === "custom" && <CustomItemForm day={day} onDone={() => setSheet(null)} />}
          </div>
        </div>
      )}
      <AddPlaceDialog open={sheet === "new-place"} onClose={() => setSheet(null)} />
    </div>
  );
}

function PoolPicker({ day, onDone }: { day: string; onDone: () => void }) {
  const t = useTranslations("schedule");
  const { places, items, addPlaceToDay } = useTripData();
  const scheduled = new Set(items.map((i) => i.place_id));
  const free = places.filter((p) => !scheduled.has(p.id));
  return (
    <ul className="flex flex-col gap-2">
      {free.map((p) => (
        <li key={p.id}>
          <button type="button" onClick={() => { addPlaceToDay(p.id, day); onDone(); }}
            className="btn btn-soft w-full justify-start p-3 text-start font-normal">
            <PlaceSummary place={p} compact />
          </button>
        </li>
      ))}
      {free.length === 0 && <li className="text-center text-sm text-muted">{t("allPlanned")}</li>}
    </ul>
  );
}

function toMinutes(t: string): number {
  const [h, m] = t.split(":").map(Number);
  return h * 60 + m;
}


const DESKTOP_QUERY = "(min-width: 768px)";

/** True at the md breakpoint and up. Renders the phone layout on the server and switches after hydration. */
function useIsDesktop(): boolean {
  return useSyncExternalStore(
    (cb) => {
      const mq = window.matchMedia(DESKTOP_QUERY);
      mq.addEventListener("change", cb);
      return () => mq.removeEventListener("change", cb);
    },
    () => window.matchMedia(DESKTOP_QUERY).matches,
    () => false,
  );
}

/** Running number of each place stop (notes and flights are not numbered). */
function stopNumbers(list: ItineraryItem[]): Map<string, number> {
  const m = new Map<string, number>();
  for (const i of list) if (i.kind === "place") m.set(i.id, m.size + 1);
  return m;
}
