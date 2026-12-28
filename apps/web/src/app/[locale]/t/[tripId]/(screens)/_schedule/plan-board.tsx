"use client";

import { useTranslations } from "next-intl";
import { Fragment, useEffect, useMemo, useRef, useState } from "react";
import {
  DndContext, DragOverlay, KeyboardSensor, MouseSensor, TouchSensor, pointerWithin, rectIntersection,
  useDraggable, useDroppable, useSensor, useSensors,
  type CollisionDetection, type DragEndEvent, type DragMoveEvent, type DragStartEvent,
} from "@dnd-kit/core";
import { dayColor, sortOrderBetween, type ItineraryItem, type Place } from "@trip/core";
import { AddPlaceDialog } from "@/components/add-place-dialog";
import { LookTile } from "@/components/category-icon";
import { TripMapLazy, useMapHomes, useMapLayers } from "@/components/trip-map-lazy";
import { tripToday } from "@/lib/days";
import { planDayLegs, useDayLegs, type LegPlan } from "@/lib/routes/legs";
import { useStays } from "@/lib/stays/store";
import { estimateMinutes } from "@/lib/timeline";
import { useTripData } from "@/lib/trip-data";
import { useFormat } from "@/lib/trip-format";
import { CustomItemForm } from "./custom-item-form";
import { ItemFields } from "./item-row";
import { LegRow, ModeIcon } from "./leg-row";
import { StayDayBottom, StayDayTop } from "./stay-band";

const POOL_PREFIX = "pool:";
/** Droppables that take nothing. Days scrolled out of sight reach under the places list and the map. */
const COVER_PREFIX = "cover:";

/** DOM id of an item's card, read while dragging to work out where a card would land. */
const cardId = (itemId: string) => `plan-card-${itemId}`;

type Drop = { day: string; index: number };
type DayLegs = ReturnType<typeof useDayLegs>;
const NO_LEGS: LegPlan[] = [];

/** The day under the pointer (or, with the keyboard, under the card), unless something covers it there. */
const dayUnderCard: CollisionDetection = (args) => {
  const hits = args.pointerCoordinates ? pointerWithin(args) : rectIntersection(args);
  return hits.some((h) => String(h.id).startsWith(COVER_PREFIX)) ? [] : hits;
};

/** Computers: every day side by side, the unplanned places next to them and the whole trip on a map below. */
export function PlanBoard() {
  const t = useTranslations("schedule");
  const tn = useTranslations("nav");
  const f = useFormat();
  const { tripId, days, items, places, itemsOfDay, placeById, destination, addPlaceToDay, updateItem } = useTripData();
  const today = tripToday(destination.timezone);
  /** The one day on the map, or null for the whole trip. Only this day's exact routes are fetched. */
  const [focus, setFocus] = useState<string | null>(null);
  const [dragging, setDragging] = useState<{ id: string; place?: Place; item?: ItineraryItem } | null>(null);
  const [drop, setDrop] = useState<Drop | null>(null);

  const planKey = focus ? JSON.stringify(planDayLegs(itemsOfDay(focus), placeById, focus, destination.timezone, today)) : "";
  const plans = useMemo(() => (planKey ? (JSON.parse(planKey) as LegPlan[]) : NO_LEGS), [planKey]);
  const legs = useDayLegs(tripId, plans);
  const visible = useMemo(() => (focus ? [focus] : days), [focus, days]);
  const { mapDays, pool } = useMapLayers(days, visible, items, places, true, legs);
  const homes = useMapHomes(useStays().stays, visible);

  const sensors = useSensors(
    useSensor(MouseSensor, { activationConstraint: { distance: 5 } }),
    useSensor(TouchSensor, { activationConstraint: { delay: 200, tolerance: 6 } }),
    useSensor(KeyboardSensor),
  );

  /** Where the dragged card would land: before the first card whose middle is below its own. */
  function dropAt(e: DragMoveEvent): Drop | null {
    const rect = e.active.rect.current.translated;
    if (!e.over || !rect) return null;
    const day = String(e.over.id);
    const middle = rect.top + rect.height / 2;
    const others = itemsOfDay(day).filter((i) => i.id !== e.active.id);
    const index = others.findIndex((i) => {
      const r = document.getElementById(cardId(i.id))?.getBoundingClientRect();
      return r && r.top + r.height / 2 > middle;
    });
    return { day, index: index < 0 ? others.length : index };
  }

  function onDragStart(e: DragStartEvent) {
    const id = String(e.active.id);
    if (id.startsWith(POOL_PREFIX)) setDragging({ id, place: placeById.get(id.slice(POOL_PREFIX.length)) });
    else {
      const item = items.find((i) => i.id === id);
      setDragging({ id, item, place: item?.place_id ? placeById.get(item.place_id) : undefined });
    }
  }

  function onDragMove(e: DragMoveEvent) {
    const next = dropAt(e);
    setDrop((d) => (d?.day === next?.day && d?.index === next?.index ? d : next));
  }

  function stopDragging() {
    setDragging(null);
    setDrop(null);
  }

  function onDragEnd(e: DragEndEvent) {
    const to = dropAt(e);
    stopDragging();
    if (!to) return;
    const id = String(e.active.id);
    const others = itemsOfDay(to.day).filter((i) => i.id !== id);
    const order = sortOrderBetween(others[to.index - 1]?.sort_order, others[to.index]?.sort_order);
    if (id.startsWith(POOL_PREFIX)) {
      addPlaceToDay(id.slice(POOL_PREFIX.length), to.day, order);
      return;
    }
    const item = items.find((i) => i.id === id);
    const unmoved = item?.day === to.day && itemsOfDay(to.day).findIndex((i) => i.id === id) === to.index;
    if (!unmoved) updateItem(id, { day: to.day, sort_order: order });
  }

  return (
    <DndContext sensors={sensors} collisionDetection={dayUnderCard} onDragStart={onDragStart} onDragMove={onDragMove}
      onDragEnd={onDragEnd} onDragCancel={stopDragging}>
      <h1 className="sr-only">{tn("plan")}</h1>
      <div className="flex h-[calc(100dvh-68px)] min-h-[560px] gap-4 p-4 lg:px-6">
        <UnplannedPlaces />
        <div className="flex min-w-0 flex-1 flex-col gap-4">
          <div className="min-h-0 flex-1 overflow-auto rounded-3xl">
            <div className="flex min-h-full gap-2.5">
              {days.map((day, i) => (
                <DayColumn key={day} day={day} index={i} isToday={day === today} focused={day === focus} legs={legs}
                  onFocus={() => setFocus(day === focus ? null : day)} draggingId={dragging?.id}
                  dropIndex={drop?.day === day ? drop.index : null} today={today} />
              ))}
            </div>
          </div>
          <Cover id="map" label={t("tripMap")} className="relative h-[30dvh] min-h-[190px] shrink-0 overflow-hidden rounded-3xl">
            <TripMapLazy days={mapDays} pool={pool} homes={homes} fitKey={focus ?? "trip"} />
          </Cover>
        </div>
      </div>

      <DragOverlay dropAnimation={null}>
        {dragging && (dragging.item || dragging.place) && (
          <div className="flex w-52 -rotate-2 items-center gap-2.5 rounded-2xl bg-surface p-2.5 text-sm font-medium shadow-float outline-2 outline-accent">
            <LookTile item={dragging.item} place={dragging.place} />
            <span className="min-w-0">{dragging.item ? f.itemTitle(dragging.item, dragging.place) : dragging.place?.name}</span>
          </div>
        )}
      </DragOverlay>
    </DndContext>
  );
}

function Cover({ id, label, className, children }: { id: string; label: string; className: string; children: React.ReactNode }) {
  const { setNodeRef } = useDroppable({ id: `${COVER_PREFIX}${id}` });
  return <section ref={setNodeRef} aria-label={label} className={className}>{children}</section>;
}

type DayColumnProps = {
  day: string;
  index: number;
  isToday: boolean;
  focused: boolean;
  onFocus: () => void;
  /** Exact routes, for the focused day only. */
  legs: DayLegs;
  draggingId: string | undefined;
  /** Where the dragged card would land among the day's other cards, or null when it is over another day. */
  dropIndex: number | null;
  today: string;
};

function DayColumn({ day, index, isToday, focused, onFocus, legs, draggingId, dropIndex, today }: DayColumnProps) {
  const t = useTranslations("schedule");
  const tt = useTranslations("timeline");
  const f = useFormat();
  const { itemsOfDay, placeById, destination, updateItem } = useTripData();
  const { setNodeRef } = useDroppable({ id: day });
  const box = useRef<HTMLElement | null>(null);
  const [adding, setAdding] = useState(false);
  const color = dayColor(index);
  const list = itemsOfDay(day);
  const plans = new Map(planDayLegs(list, placeById, day, destination.timezone, today).map((p) => [p.toItemId, p]));
  const others = list.filter((i) => i.id !== draggingId);
  /** The card the drop line is drawn before; undefined draws it at the end, null not at all (a card over its own spot). */
  const inPlace = list.findIndex((i) => i.id === draggingId) === dropIndex;
  const before = dropIndex === null || inPlace ? null : others[dropIndex]?.id;

  // A long trip opens at today rather than at its first day.
  useEffect(() => {
    if (isToday) box.current?.scrollIntoView({ block: "nearest", inline: "start" });
  }, [isToday]);

  return (
    <section ref={(el) => { setNodeRef(el); box.current = el; }} aria-label={f.numberedDay(day, index)}
      className={`flex shrink-0 grow basis-0 flex-col gap-2 rounded-3xl p-3 transition-colors ${focused ? "min-w-[290px]" : "min-w-[212px]"} ${
        dropIndex !== null ? "bg-accent-tint" : "bg-coral-tint"}`}>
      <h2 className="font-display text-base font-bold">
        <button type="button" onClick={onFocus} aria-pressed={focused} title={focused ? t("showTrip") : t("showDay", { day: f.shortDay(day) })}
          className="flex h-10 w-full items-center gap-2 rounded-xl px-2 text-start transition-colors hover:bg-white/60"
          style={focused ? { background: color, color: "#fff" } : undefined}>
          <span aria-hidden="true" className="size-3 shrink-0 rounded-full" style={{ background: focused ? "#fff" : color }} />
          <span className="truncate">{f.shortDay(day)}</span>
          {isToday && <span className="ms-auto shrink-0 rounded-full bg-sun px-2 py-0.5 text-xs text-sun-ink">{tt("today")}</span>}
        </button>
      </h2>
      <StayDayTop day={day} />
      <ol className="flex flex-col">
        {list.map((item, i) => {
          const number = item.kind === "place" ? list.slice(0, i + 1).filter((x) => x.kind === "place").length : null;
          const plan = plans.get(item.id);
          const exact = focused ? legs.get(item.id) : undefined;
          return (
            <Fragment key={item.id}>
              {before === item.id && <DropLine />}
              {exact
                ? <LegRow plan={exact.plan} url={exact.url} state={exact.state} color={color} onMode={(m) => updateItem(item.id, { travel_mode: m })} />
                : plan ? <LegGuess plan={plan} /> : i > 0 && <li aria-hidden="true" className="h-2 list-none" />}
              <DayCard item={item} number={number} color={color}
                place={item.place_id ? placeById.get(item.place_id) : undefined} />
            </Fragment>
          );
        })}
        {before === undefined && <DropLine />}
        {list.length === 0 && dropIndex === null && (
          <li className="list-none rounded-2xl border border-dashed border-muted/50 px-3 py-5 text-center text-sm text-muted">{t("dropHere")}</li>
        )}
      </ol>
      <StayDayBottom day={day} />
      {adding ? <CustomItemForm day={day} onDone={() => setAdding(false)} /> : (
        <button type="button" onClick={() => setAdding(true)} className="link-action min-h-10 px-2 text-start text-sm font-medium">
          + {t("addCustom")}
        </button>
      )}
    </section>
  );
}

function DropLine() {
  return <li aria-hidden="true" className="my-1 h-11 list-none rounded-2xl border-2 border-dashed border-accent bg-white/50" />;
}

/** The way to the next stop as a guess from the distance, so opening a trip asks for no routes. */
function LegGuess({ plan }: { plan: LegPlan }) {
  const f = useFormat();
  const tl = useTranslations("labels");
  return (
    <li className="flex list-none items-center gap-1.5 py-1 ps-5 text-[13px] text-muted">
      <ModeIcon mode={plan.mode} className="shrink-0" />
      <span className="sr-only">{tl(`travel.${plan.mode}`)}</span>
      ~{f.duration(estimateMinutes(plan.mode, plan.straightM))}
    </li>
  );
}

function DayCard({ item, place, number, color }: {
  item: ItineraryItem; place: Place | undefined; number: number | null; color: string;
}) {
  const t = useTranslations("schedule");
  const f = useFormat();
  const { updateItem, deleteItem } = useTripData();
  const [open, setOpen] = useState(false);
  const { attributes, listeners, setNodeRef, setActivatorNodeRef, isDragging } = useDraggable({ id: item.id });
  const title = f.itemTitle(item, place);
  return (
    <li id={cardId(item.id)} ref={setNodeRef} className="list-none">
      <div className={`rounded-2xl bg-surface ${isDragging ? "opacity-40" : ""}`}>
        <div className="flex items-center">
          {/* The mouse and touch can drag from the whole card; the keyboard drags from the handle. */}
          <button type="button" aria-expanded={open} onClick={() => setOpen((o) => !o)}
            onMouseDown={listeners?.onMouseDown as React.MouseEventHandler | undefined}
            onTouchStart={listeners?.onTouchStart as React.TouchEventHandler | undefined}
            className="flex min-w-0 flex-1 items-center gap-2.5 rounded-2xl p-2.5 text-start">
            <span className="relative">
              <LookTile item={item} place={place} />
              {number !== null && (
                <span className="absolute -end-1.5 -top-1.5 flex size-[18px] items-center justify-center rounded-full text-[10px] font-bold text-white ring-2 ring-white"
                  style={{ background: color }}>{number}</span>
              )}
            </span>
            <span className="min-w-0 flex-1">
              <span className="line-clamp-2 text-[15px] leading-snug font-medium break-words" dir="auto">{title}</span>
              <span className="block text-[13px] text-muted tabular-nums">
                {item.start_time ? item.start_time.slice(0, 5) : f.itemLabel(item, place)}
                {item.duration_minutes ? ` · ${f.duration(item.duration_minutes)}` : ""}
              </span>
            </span>
          </button>
          <button ref={setActivatorNodeRef} type="button" {...attributes} {...listeners} aria-label={t("drag", { title })}
            className="flex h-11 w-7 shrink-0 cursor-grab touch-none items-center justify-center text-muted active:cursor-grabbing">
            <svg aria-hidden="true" width="12" height="18" viewBox="0 0 12 18" fill="currentColor">
              {[3, 9, 15].flatMap((y) => [<circle key={`a${y}`} cx="3" cy={y} r="1.6" />, <circle key={`b${y}`} cx="9" cy={y} r="1.6" />])}
            </svg>
          </button>
        </div>
        {open && (
          <div className="flex flex-col gap-2 px-2.5 pb-2.5">
            {item.notes && <p className="text-[13px] whitespace-pre-line text-muted" dir="auto">{item.notes}</p>}
            <ItemFields item={item} title={title} onUpdate={(patch) => updateItem(item.id, patch)} onDelete={() => deleteItem(item.id)} />
            <MoveToDay item={item} />
          </div>
        )}
      </div>
    </li>
  );
}

/** Moves a card to the end of another day, for a day that is far to drag to. */
function MoveToDay({ item }: { item: ItineraryItem }) {
  const t = useTranslations("schedule");
  const f = useFormat();
  const { days, itemsOfDay, updateItem } = useTripData();
  return (
    <select aria-label={t("moveToDay")} value={item.day}
      onChange={(e) => updateItem(item.id, { day: e.target.value, sort_order: sortOrderBetween(itemsOfDay(e.target.value).at(-1)?.sort_order, undefined) })}
      className="h-8 rounded-lg border border-line bg-surface px-1.5 text-xs">
      {days.map((d, i) => <option key={d} value={d}>{f.numberedDay(d, i)}</option>)}
    </select>
  );
}

function UnplannedPlaces() {
  const t = useTranslations("schedule");
  const tp = useTranslations("pool");
  const { places, items } = useTripData();
  const [query, setQuery] = useState("");
  const [adding, setAdding] = useState(false);
  const planned = new Set(items.map((i) => i.place_id));
  const free = places.filter((p) => !planned.has(p.id));
  const wanted = query.trim().toLocaleLowerCase();
  const shown = wanted ? free.filter((p) => p.name.toLocaleLowerCase().includes(wanted)) : free;
  return (
    <Cover id="places" label={t("notPlanned")} className="flex w-[232px] shrink-0 flex-col gap-3 rounded-3xl bg-accent-tint p-4">
      <div className="flex items-center justify-between gap-2">
        <h2 className="font-display text-[17px] leading-tight font-bold">{t("notPlanned")}</h2>
        <button type="button" onClick={() => setAdding(true)} aria-label={t("addPlace").replace("+ ", "")}
          className="btn size-11 shrink-0 rounded-2xl bg-accent text-2xl font-normal text-white">+</button>
      </div>
      <input type="search" value={query} onChange={(e) => setQuery(e.target.value)} aria-label={t("searchPlaces")} placeholder={t("searchPlaces")}
        className="h-11 w-full rounded-2xl bg-surface px-3.5 text-[15px] placeholder:text-muted" />
      {free.length > 0 && <p className="text-[13px] text-muted">{t("dragToDay")}</p>}
      <ul className="-mx-1 flex min-h-0 flex-1 flex-col gap-2 overflow-y-auto px-1">
        {shown.map((p) => <PlaceCard key={p.id} place={p} />)}
        {shown.length === 0 && <li className="py-4 text-center text-sm text-muted">{free.length ? tp("noMatch") : t("noFreePlaces")}</li>}
      </ul>
      <AddPlaceDialog open={adding} onClose={() => setAdding(false)} />
    </Cover>
  );
}

function PlaceCard({ place }: { place: Place }) {
  const tl = useTranslations("labels");
  const { attributes, listeners, setNodeRef, isDragging } = useDraggable({ id: `${POOL_PREFIX}${place.id}` });
  return (
    <li ref={setNodeRef} {...attributes} {...listeners}
      className={`flex cursor-grab items-center gap-2.5 rounded-2xl bg-surface p-2.5 transition-shadow hover:shadow-card ${isDragging ? "opacity-40" : ""}`}>
      <LookTile place={place} />
      <span className="min-w-0">
        <span className="line-clamp-2 text-[15px] leading-snug font-medium break-words" dir="auto">{place.name}</span>
        <span className="block text-[13px] text-muted">{tl(`category.${place.category}`)}</span>
      </span>
    </li>
  );
}
