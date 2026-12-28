"use client";

import { useTranslations } from "next-intl";
import Link from "next/link";
import { Fragment, useEffect, useMemo, useRef, useState, type RefObject } from "react";
import {
  DndContext, DragOverlay, KeyboardSensor, MouseSensor, TouchSensor, pointerWithin, rectIntersection,
  useDraggable, useDroppable, useSensor, useSensors,
  type CollisionDetection, type DragEndEvent, type DragMoveEvent, type DragStartEvent,
} from "@dnd-kit/core";
import { dayColor, nightCoverage, sortOrderBetween, type ItineraryItem, type Place, type Stay } from "@trip/core";
import { AddPlaceDialog } from "@/components/add-place-dialog";
import { CategoryIcon, LookTile, itemLook } from "@/components/category-icon";
import { DayPicker } from "@/components/day-picker";
import { NightPill } from "@/components/night-pill";
import { Chevron } from "@/components/pick-menu";
import { TripMapLazy, useMapHomes, useMapLayers } from "@/components/trip-map-lazy";
import { tripToday } from "@/lib/days";
import { planDayLegs, useDayLegs, type LegPlan } from "@/lib/routes/legs";
import { hhmm } from "@/lib/stays/look";
import { nightRuns } from "@/lib/stays/nights";
import { useStays } from "@/lib/stays/store";
import { estimateMinutes } from "@/lib/timeline";
import { useTripData } from "@/lib/trip-data";
import { useFormat } from "@/lib/trip-format";
import { useTripHref } from "@/lib/use-trip-path";
import { CustomItemForm } from "./custom-item-form";
import { ItemFields } from "./item-row";
import { LegRow, ModeIcon } from "./leg-row";

const POOL_PREFIX = "pool:";

/** DOM id of an item's card, read while dragging to work out where a card would land. */
const cardId = (itemId: string) => `plan-card-${itemId}`;

type Drop = { day: string; index: number };
type DayLegs = ReturnType<typeof useDayLegs>;
const NO_LEGS: LegPlan[] = [];

const inside = (r: DOMRect, { x, y }: { x: number; y: number }) => x >= r.left && x <= r.right && y >= r.top && y <= r.bottom;

/**
 * The day under the pointer (or, with the keyboard, under the card). Days scrolled out of sight reach
 * under the map and the places along the bottom, and those stay put while the page scrolls, so what
 * covers a day is looked up as it is now.
 */
const dayUnderCard: CollisionDetection = (args) => {
  const rect = args.collisionRect;
  const at = args.pointerCoordinates ?? { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 };
  const board = document.querySelector("[data-days]")?.getBoundingClientRect();
  if (!board || at.x < board.left || at.x > board.right) return [];
  if ([...document.querySelectorAll("[data-cover]")].some((el) => inside(el.getBoundingClientRect(), at))) return [];
  return args.pointerCoordinates ? pointerWithin(args) : rectIntersection(args);
};

/** Computers: every day side by side, the trip's map beside them and the unplanned places along the bottom. */
export function PlanBoard() {
  const t = useTranslations("schedule");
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
  const { stays } = useStays();
  const homes = useMapHomes(stays, visible);
  const runs = useMemo(() => nightRuns(nightCoverage(days, stays)), [days, stays]);
  const href = useTripHref();
  const box = useRef<HTMLDivElement>(null);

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
      <div className="flex min-h-[calc(100dvh-328px)] flex-1 items-stretch gap-5 px-5 lg:gap-7 lg:px-7">
        <div className="relative flex min-w-0 flex-1 flex-col">
          <div ref={box} data-days className="flex flex-1 overflow-x-auto pt-5 pb-5">
            <div className="grid flex-1 grid-rows-[1fr_auto] gap-x-5 gap-y-5"
              style={{ gridTemplateColumns: days.map((d) => (d === focus ? "minmax(290px,1.6fr)" : "minmax(156px,1fr)")).join(" ") }}>
              {days.map((day, i) => (
                <DayColumn key={day} day={day} index={i} isToday={day === today} focused={day === focus} legs={legs} box={box}
                  onFocus={() => setFocus(day === focus ? null : day)} draggingId={dragging?.id}
                  dropIndex={drop?.day === day ? drop.index : null} today={today} />
              ))}
              {runs.map((run) => (
                <Link key={run.night} href={href("/stays")} className="min-w-0 rounded-full transition hover:brightness-110"
                  style={{ gridRow: 2, gridColumn: `${run.start + 1} / span ${run.length}` }}>
                  <NightPill run={run} />
                </Link>
              ))}
            </div>
          </div>
          <DayArrows box={box} />
        </div>
        <section data-cover aria-label={t("tripMap")}
          className="sticky top-4 z-10 -mt-24 mb-5 h-[calc(100dvh-256px)] min-h-[320px] w-[260px] shrink-0 self-start overflow-hidden rounded-[20px] border-[5px] border-surface bg-surface shadow-float lg:w-[384px]">
          <TripMapLazy days={mapDays} pool={pool} homes={homes} fitKey={focus ?? "trip"} className="h-full w-full overflow-hidden rounded-2xl" />
        </section>
      </div>
      <UnplannedPlaces />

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

/** Buttons to the days that don't fit, for a mouse that only scrolls up and down. */
function DayArrows({ box }: { box: RefObject<HTMLDivElement | null> }) {
  const t = useTranslations("schedule");
  const [more, setMore] = useState({ before: false, after: false });
  useEffect(() => {
    const el = box.current;
    if (!el) return;
    const measure = () => {
      const from = Math.abs(el.scrollLeft);
      const next = { before: from > 8, after: from + el.clientWidth < el.scrollWidth - 8 };
      setMore((m) => (m.before === next.before && m.after === next.after ? m : next));
    };
    const sizes = new ResizeObserver(measure);
    sizes.observe(el);
    if (el.firstElementChild) sizes.observe(el.firstElementChild);
    el.addEventListener("scroll", measure, { passive: true });
    return () => {
      sizes.disconnect();
      el.removeEventListener("scroll", measure);
    };
  }, [box]);
  const go = (way: 1 | -1) => {
    const el = box.current;
    if (!el) return;
    const rtl = getComputedStyle(el).direction === "rtl" ? -1 : 1;
    const calm = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    el.scrollBy({ left: way * rtl * el.clientWidth * 0.7, behavior: calm ? "auto" : "smooth" });
  };
  return (["before", "after"] as const).filter((side) => more[side]).map((side) => (
    <button key={side} type="button" onClick={() => go(side === "after" ? 1 : -1)} aria-label={t(side === "after" ? "laterDays" : "earlierDays")}
      className={`absolute top-6 z-20 flex size-11 items-center justify-center rounded-full bg-surface text-ink shadow-float transition-colors hover:bg-lavender ${
        side === "after" ? "-end-6 lg:-end-7" : "-start-4 lg:-start-6"}`}>
      <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2"
        strokeLinecap="round" strokeLinejoin="round" className={side === "after" ? "rtl:-scale-x-100" : "ltr:-scale-x-100"}><path d="M9 6l6 6-6 6" /></svg>
    </button>
  ));
}

type DayColumnProps = {
  day: string;
  index: number;
  isToday: boolean;
  focused: boolean;
  /** What the days scroll in. */
  box: RefObject<HTMLDivElement | null>;
  onFocus: () => void;
  /** Exact routes, for the focused day only. */
  legs: DayLegs;
  draggingId: string | undefined;
  /** Where the dragged card would land among the day's other cards, or null when it is over another day. */
  dropIndex: number | null;
  today: string;
};

function DayColumn({ day, index, isToday, focused, box, onFocus, legs, draggingId, dropIndex, today }: DayColumnProps) {
  const t = useTranslations("schedule");
  const tt = useTranslations("timeline");
  const f = useFormat();
  const { itemsOfDay, placeById, destination, updateItem } = useTripData();
  const { stays } = useStays();
  const { setNodeRef } = useDroppable({ id: day });
  const column = useRef<HTMLElement | null>(null);
  const [adding, setAdding] = useState(false);
  const color = dayColor(index);
  const list = itemsOfDay(day);
  const plans = new Map(planDayLegs(list, placeById, day, destination.timezone, today).map((p) => [p.toItemId, p]));
  const others = list.filter((i) => i.id !== draggingId);
  /** The card the drop line is drawn before; undefined draws it at the end, null not at all (a card over its own spot). */
  const inPlace = list.findIndex((i) => i.id === draggingId) === dropIndex;
  const before = dropIndex === null || inPlace ? null : others[dropIndex]?.id;
  const hotels = stays.filter((s) => s.kind === "hotel");
  /** Check-ins, each with the first stop that starts after it; a hotel or a day without times has it at the end. */
  const checkIns = hotels.filter((s) => s.check_in === day).map((stay) => ({
    stay, before: list.find((i) => stay.check_in_time && i.start_time && i.start_time > stay.check_in_time)?.id,
  }));
  const checkInRows = (itemId?: string) =>
    checkIns.filter((c) => c.before === itemId).map(({ stay }) => <HotelRow key={stay.id} stay={stay} what="in" color={color} />);

  // A long trip opens at today rather than at its first day.
  useEffect(() => {
    const [el, around] = [column.current?.getBoundingClientRect(), box.current];
    if (!isToday || !el || !around) return;
    const edge = around.getBoundingClientRect();
    around.scrollLeft += getComputedStyle(around).direction === "rtl" ? el.right - edge.right : el.left - edge.left;
  }, [isToday, box]);

  return (
    <section ref={(el) => { setNodeRef(el); column.current = el; }} aria-label={f.numberedDay(day, index)}
      style={{ gridRow: 1, gridColumn: index + 1 }}
      className={`group/day flex min-w-0 flex-col rounded-t-lg rounded-b-2xl transition-colors ${dropIndex !== null ? "bg-accent-tint/60" : ""}`}>
      <h2>
        <button type="button" onClick={onFocus} aria-pressed={focused} title={focused ? t("showTrip") : t("showDay", { day: f.shortDay(day) })}
          className="flex h-[54px] w-full items-baseline gap-2.5 rounded-t-lg border-b-[3px] px-0.5 text-start transition-colors hover:bg-lavender"
          style={{ borderColor: color, ...(focused && { background: `${color}1A` }) }}>
          <span className="font-title text-[44px] leading-[52px] font-extrabold" style={{ color }}>{f.dayLabel(day).day}</span>
          <span className="truncate text-[15px] font-medium">{f.longWeekday(day)}</span>
          {isToday && <span className="ms-auto shrink-0 self-center rounded-full bg-sun px-2 py-0.5 text-xs font-bold text-sun-ink">{tt("today")}</span>}
        </button>
      </h2>
      <ol className="flex flex-col pt-3">
        {hotels.filter((s) => s.check_out === day).map((s) => <HotelRow key={s.id} stay={s} what="out" color={color} />)}
        {list.map((item, i) => {
          const number = item.kind === "place" ? list.slice(0, i + 1).filter((x) => x.kind === "place").length : null;
          const plan = plans.get(item.id);
          const exact = focused ? legs.get(item.id) : undefined;
          return (
            <Fragment key={item.id}>
              {checkInRows(item.id)}
              {before === item.id && <DropLine />}
              {exact
                ? <LegRow plan={exact.plan} url={exact.url} state={exact.state} color={color} onMode={(m) => updateItem(item.id, { travel_mode: m })} />
                : plan && <LegGuess plan={plan} />}
              <DayCard item={item} number={number} color={color}
                place={item.place_id ? placeById.get(item.place_id) : undefined} />
            </Fragment>
          );
        })}
        {before === undefined && <DropLine />}
        {list.length === 0 && dropIndex === null && <li className="list-none py-2 text-[15px] text-muted">{t("dropHere")}</li>}
        {checkInRows()}
      </ol>
      {adding ? <div className="pt-2"><CustomItemForm day={day} onDone={() => setAdding(false)} /></div> : (
        <button type="button" onClick={() => setAdding(true)}
          className={`link-action min-h-11 rounded-xl py-1.5 text-start text-sm font-medium transition-opacity focus-visible:opacity-100 group-hover/day:opacity-100 [@media(hover:none)]:opacity-100 ${
            focused ? "" : "opacity-0"}`}>
          + {t("addCustom")}
        </button>
      )}
    </section>
  );
}

/** Checking in or out, among the day's stops. Hotels are changed on the bookings page. */
function HotelRow({ stay, what, color }: { stay: Stay; what: "in" | "out"; color: string }) {
  const tc = useTranslations("common");
  const href = useTripHref();
  return (
    <li className="list-none">
      <Link href={href("/stays")} title={stay.name} className="flex gap-2.5 rounded-xl py-1.5 hover:bg-lavender">
        <span className="flex h-6 w-[22px] shrink-0 items-center" style={{ color }}><CategoryIcon icon="lodging" size={21} /></span>
        <span className="min-w-0">
          <span className="block text-base leading-6 font-medium">{tc(what === "in" ? "checkIn" : "checkOut")}</span>
          <span className="block text-sm text-muted tabular-nums">{hhmm(what === "in" ? stay.check_in_time : stay.check_out_time)}</span>
        </span>
      </Link>
    </li>
  );
}

function DropLine() {
  return <li aria-hidden="true" className="my-1 h-11 list-none rounded-xl border-2 border-dashed border-accent bg-white/60" />;
}

/** The way to the next stop as a guess from the distance, so opening a trip asks for no routes. */
function LegGuess({ plan }: { plan: LegPlan }) {
  const f = useFormat();
  const tl = useTranslations("labels");
  return (
    <li className="flex list-none items-center gap-1.5 py-0.5 ps-8 text-sm text-muted">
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
      <div className={`group/card relative rounded-xl transition-colors hover:bg-lavender ${open ? "bg-lavender" : ""} ${isDragging ? "opacity-40" : ""}`}>
        {/* The mouse and touch can drag from the whole card; the keyboard drags from the handle. */}
        <button type="button" aria-expanded={open} onClick={() => setOpen((o) => !o)}
          onMouseDown={listeners?.onMouseDown as React.MouseEventHandler | undefined}
          onTouchStart={listeners?.onTouchStart as React.TouchEventHandler | undefined}
          className="flex w-full items-start gap-2.5 rounded-xl py-1.5 text-start">
          <span className="flex w-[22px] shrink-0 flex-col items-center" style={{ color }}>
            <span className="flex h-6 items-center"><CategoryIcon icon={itemLook(item, place).icon} size={21} /></span>
            {/* The stop's number on the map. */}
            {number !== null && (
              <span className="mt-px flex size-[18px] items-center justify-center rounded-full text-[11px] leading-none font-bold text-white" style={{ background: color }}>{number}</span>
            )}
          </span>
          <span className="min-w-0 flex-1">
            <span className="line-clamp-3 text-base leading-6 font-medium break-words"><bdi>{title}</bdi></span>
            <span className="block text-sm text-muted tabular-nums">
              {item.start_time ? item.start_time.slice(0, 5) : f.itemLabel(item, place)}
              {item.duration_minutes ? `, ${f.duration(item.duration_minutes)}` : ""}
            </span>
          </span>
        </button>
        <button ref={setActivatorNodeRef} type="button" {...attributes} {...listeners} aria-label={t("drag", { title })}
          className="absolute end-0 top-0 flex h-9 w-6 cursor-grab touch-none items-center justify-center rounded-xl bg-lavender text-muted opacity-0 transition-opacity group-hover/card:opacity-100 focus-visible:opacity-100 active:cursor-grabbing">
          <svg aria-hidden="true" width="12" height="18" viewBox="0 0 12 18" fill="currentColor">
            {[3, 9, 15].flatMap((y) => [<circle key={`a${y}`} cx="3" cy={y} r="1.6" />, <circle key={`b${y}`} cx="9" cy={y} r="1.6" />])}
          </svg>
        </button>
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
    <DayPicker label={t("moveToDay")} value={item.day}
      onPick={(day) => day !== item.day && updateItem(item.id, { day, sort_order: sortOrderBetween(itemsOfDay(day).at(-1)?.sort_order, undefined) })}
      className="flex h-8 items-center justify-between gap-2 rounded-lg border border-line bg-surface px-2 text-xs">
      <span className="truncate">{f.numberedDay(item.day, days.indexOf(item.day))}</span>
      <Chevron className="text-muted" />
    </DayPicker>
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
    <section data-cover aria-label={t("notPlanned")} className="sticky bottom-0 z-20 flex h-[78px] items-center gap-3 bg-lavender px-5 lg:gap-4 lg:px-7">
      <h2 className="shrink-0 text-base font-bold">{t("notPlanned")}</h2>
      {free.length > 5 && (
        <input type="search" value={query} onChange={(e) => setQuery(e.target.value)} aria-label={t("searchPlaces")} placeholder={t("searchPlaces")}
          className="hidden h-11 w-40 shrink-0 rounded-full bg-surface px-4 text-[15px] placeholder:text-muted lg:block" />
      )}
      <ul className="flex min-w-0 items-center gap-2.5 overflow-x-auto py-2 [scrollbar-width:thin]">
        {shown.map((p) => <PlacePill key={p.id} place={p} />)}
        {shown.length === 0 && <li className="shrink-0 text-[15px] text-muted">{free.length ? tp("noMatch") : t("noFreePlaces")}</li>}
      </ul>
      <button type="button" onClick={() => setAdding(true)} className="flex h-11 shrink-0 items-center rounded-full px-3 text-[15px] font-bold text-[#C2183E] transition-colors hover:bg-surface">
        {tp("add")}
      </button>
      {free.length > 0 && <p className="ms-auto hidden shrink-0 text-[15px] text-muted xl:block">{t("dragToDay")}</p>}
      <AddPlaceDialog open={adding} onClose={() => setAdding(false)} />
    </section>
  );
}

function PlacePill({ place }: { place: Place }) {
  const { attributes, listeners, setNodeRef, isDragging } = useDraggable({ id: `${POOL_PREFIX}${place.id}` });
  return (
    <li ref={setNodeRef} {...attributes} {...listeners}
      className={`flex h-11 shrink-0 cursor-grab items-center gap-2 rounded-full bg-surface px-3.5 text-[15px] font-medium transition-shadow hover:shadow-card ${isDragging ? "opacity-40" : ""}`}>
      <CategoryIcon icon={place.category} size={19} className="text-[#C2183E]" />
      <span className="max-w-56 truncate" dir="auto">{place.name}</span>
    </li>
  );
}
