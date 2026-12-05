import type { ItineraryItem, Place } from "@trip/core";

/** One itinerary item joined to its place, with its time in minutes since midnight. */
export type TimelineEntry = {
  item: ItineraryItem;
  place: Place | undefined;
  /** Start in minutes since midnight, or null for "anytime" items. */
  start: number | null;
  /** End in minutes, when both start and duration are known. */
  end: number | null;
};

/** How to get from one stop to the next, estimated from straight-line distance. */
export type Leg = {
  mode: "walk" | "transit";
  /** Straight-line distance in metres. */
  meters: number;
  /** Rough travel time in minutes. */
  minutes: number;
};

export type TimelineDay = {
  day: string;
  /** Timed items, earliest first (ties keep the schedule order). */
  timed: TimelineEntry[];
  /** Items with no start time, in schedule order. */
  anytime: TimelineEntry[];
};

/** 45 → "45 דק׳", 90 → "1:30 ש׳". */
export function formatDuration(min: number): string {
  if (min < 60) return `${min} דק׳`;
  const h = Math.floor(min / 60);
  const m = min % 60;
  return m ? `${h}:${String(m).padStart(2, "0")} ש׳` : `${h} ש׳`;
}

/** A place item's place name, else its own title. */
export function itemTitle(item: ItineraryItem, place: Place | undefined): string {
  return place?.name ?? item.title ?? "מקום שנמחק";
}

/** "09:30" or "09:30:00" to minutes since midnight. */
export function toMinutes(t: string): number {
  const [h, m] = t.split(":").map(Number);
  return h * 60 + (m || 0);
}

/** Minutes since midnight to "HH:MM" (24h). */
export function fmtClock(min: number): string {
  const m = ((Math.round(min) % 1440) + 1440) % 1440;
  return `${String(Math.floor(m / 60)).padStart(2, "0")}:${String(m % 60).padStart(2, "0")}`;
}

/** Splits each day's items into timed (by start time) and anytime (by schedule order). */
export function buildTimeline(days: string[], items: ItineraryItem[], placeById: Map<string, Place>): TimelineDay[] {
  return days.map((day) => {
    const ofDay = items.filter((i) => i.day === day).sort((a, b) => a.sort_order - b.sort_order);
    const entries = ofDay.map((item): TimelineEntry => {
      const start = item.start_time ? toMinutes(item.start_time) : null;
      const end = start !== null && item.duration_minutes ? start + item.duration_minutes : null;
      return { item, place: item.place_id ? placeById.get(item.place_id) : undefined, start, end };
    });
    return {
      day,
      // Array.prototype.sort is stable, so equal times keep their schedule order.
      timed: entries.filter((e) => e.start !== null).sort((a, b) => a.start! - b.start!),
      anytime: entries.filter((e) => e.start === null),
    };
  });
}

const EARTH_M = 6_371_000;
/** Streets are longer than a straight line. */
const DETOUR = 1.3;
const WALK_M_PER_MIN = 75; // ~4.5 km/h
/** Beyond this a tram/metro is usually the better choice in Budapest. */
const WALK_LIMIT_M = 1800;

function distance(a: Place, b: Place): number {
  const rad = Math.PI / 180;
  const dLat = (b.lat! - a.lat!) * rad;
  const dLng = (b.lng! - a.lng!) * rad;
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(a.lat! * rad) * Math.cos(b.lat! * rad) * Math.sin(dLng / 2) ** 2;
  return 2 * EARTH_M * Math.asin(Math.sqrt(h));
}

/** Walking or transit estimate between two places, or null when either has no coordinates. */
export function legBetween(a: Place | undefined, b: Place | undefined): Leg | null {
  if (a?.lat == null || a.lng == null || b?.lat == null || b.lng == null || a.id === b.id) return null;
  const meters = distance(a, b) * DETOUR;
  if (meters < 50) return null;
  if (meters <= WALK_LIMIT_M) return { mode: "walk", meters, minutes: Math.max(1, Math.round(meters / WALK_M_PER_MIN)) };
  // Transit: ~10 min waiting and walking to the stop, then ~20 km/h.
  return { mode: "transit", meters, minutes: Math.round(10 + meters / 333) };
}

export function fmtDistance(m: number): string {
  return m < 1000 ? `${Math.round(m / 10) * 10} מ׳` : `${(m / 1000).toFixed(1)} ק״מ`;
}

export function fmtLeg(leg: Leg): string {
  const how = leg.mode === "walk" ? "הליכה" : "תחבורה ציבורית";
  return `~${leg.minutes} דק׳ ${how} · ${fmtDistance(leg.meters)}`;
}

/** Hour range (whole hours) that covers every timed item, at least 08:00–22:00. */
export function hourRange(days: TimelineDay[]): { from: number; to: number } {
  let from = 8;
  let to = 22;
  for (const d of days) {
    for (const e of d.timed) {
      from = Math.min(from, Math.floor(e.start! / 60));
      to = Math.max(to, Math.ceil((e.end ?? e.start! + 60) / 60));
    }
  }
  return { from: Math.max(0, from), to: Math.min(24, to) };
}

/** Greedy lane assignment so overlapping items in the strip sit on separate rows. */
export function assignLanes(timed: TimelineEntry[]): { lanes: number; laneOf: Map<string, number> } {
  const ends: number[] = [];
  const laneOf = new Map<string, number>();
  for (const e of timed) {
    const end = e.end ?? e.start! + 60;
    let lane = ends.findIndex((x) => x <= e.start!);
    if (lane === -1) lane = ends.length;
    ends[lane] = end;
    laneOf.set(e.item.id, lane);
  }
  return { lanes: Math.max(1, ends.length), laneOf };
}
