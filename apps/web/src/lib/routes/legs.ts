"use client";

import { useEffect, useMemo, useSyncExternalStore } from "react";
import {
  WALK_SUGGEST_METERS, distanceMeters, type ItineraryItem, type Place, type RouteLeg, type TravelMode,
} from "@trip/core";

type LatLng = { lat: number; lng: number };

/** One leg of a day: from a place stop to the next place stop, and how to ask for its route. */
export type LegPlan = {
  /** The stop the leg arrives at. Its `travel_mode` holds the chosen mode. */
  toItemId: string;
  fromItemId: string;
  from: LatLng;
  to: LatLng;
  mode: TravelMode;
  /** True when the mode was picked from the distance rather than by a person. */
  auto: boolean;
  straightM: number;
  /** ISO 8601 with offset; transit only. */
  depart?: string;
  arrive?: string;
};

export type LegState =
  | { status: "loading" }
  | { status: "ok"; leg: RouteLeg }
  | { status: "none" }
  /** `message` is the server's own words, when it had any. */
  | { status: "error"; message?: string; offline?: boolean };

const toMinutes = (t: string) => {
  const [h, m] = t.split(":").map(Number);
  return h * 60 + m;
};
const toHHMM = (min: number) => {
  const c = Math.max(0, Math.min(min, 23 * 60 + 59));
  return `${String(Math.floor(c / 60)).padStart(2, "0")}:${String(c % 60).padStart(2, "0")}`;
};

/** Minutes the zone is ahead of UTC at that moment. */
function offsetMinutes(at: Date, timeZone: string): number {
  const parts = new Intl.DateTimeFormat("en-US", {
    timeZone, hourCycle: "h23", year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", second: "2-digit",
  }).formatToParts(at);
  const v = Object.fromEntries(parts.map((p) => [p.type, p.value]));
  const asUtc = Date.UTC(+v.year, +v.month - 1, +v.day, +v.hour, +v.minute, +v.second);
  return Math.round((asUtc - at.getTime()) / 60000);
}

/** "2026-12-14T13:15:00+01:00": a wall-clock time on a day in the trip's timezone. */
export function zonedIso(day: string, hhmm: string, timeZone: string): string {
  const off = offsetMinutes(new Date(`${day}T${hhmm}:00Z`), timeZone);
  const sign = off < 0 ? "-" : "+";
  const a = Math.abs(off);
  return `${day}T${hhmm}:00${sign}${String(Math.floor(a / 60)).padStart(2, "0")}:${String(a % 60).padStart(2, "0")}`;
}

/**
 * Timetables only exist from today on, so a day already past is asked about as the same weekday
 * of a coming week: the route and line are what matter there.
 */
function routingDay(day: string, today: string): string {
  if (day >= today) return day;
  const d = new Date(`${day}T00:00:00Z`);
  while (d.toISOString().slice(0, 10) < today) d.setUTCDate(d.getUTCDate() + 7);
  return d.toISOString().slice(0, 10);
}

/**
 * When a transit leg should run: leave when the previous stop ends (its time plus duration), else
 * arrive by the next stop's time, else an hour after the previous stop starts, else 10:00.
 */
function legTime(prev: ItineraryItem, next: ItineraryItem): { depart?: string; arrive?: string } {
  if (prev.start_time && prev.duration_minutes) return { depart: toHHMM(toMinutes(prev.start_time) + prev.duration_minutes) };
  if (next.start_time) return { arrive: next.start_time.slice(0, 5) };
  if (prev.start_time) return { depart: toHHMM(toMinutes(prev.start_time) + 60) };
  return { depart: "10:00" };
}

/** The legs between consecutive place stops that have coordinates. Notes and flights are skipped. */
export function planDayLegs(
  list: ItineraryItem[], placeById: Map<string, Place>, day: string, timeZone: string, today: string,
): LegPlan[] {
  const stops = list.flatMap((item) => {
    const p = item.kind === "place" && item.place_id ? placeById.get(item.place_id) : undefined;
    return p && p.lat != null && p.lng != null ? [{ item, at: { lat: p.lat, lng: p.lng } }] : [];
  });
  const date = routingDay(day, today);
  return stops.slice(1).map((b, i) => {
    const a = stops[i];
    const straightM = distanceMeters(a.at, b.at);
    const mode: TravelMode = b.item.travel_mode ?? (straightM <= WALK_SUGGEST_METERS ? "walk" : "transit");
    const t = mode === "transit" ? legTime(a.item, b.item) : {};
    return {
      toItemId: b.item.id,
      fromItemId: a.item.id,
      from: a.at,
      to: b.at,
      mode,
      auto: b.item.travel_mode == null,
      straightM,
      depart: t.depart ? zonedIso(date, t.depart, timeZone) : undefined,
      arrive: t.arrive ? zonedIso(date, t.arrive, timeZone) : undefined,
    };
  });
}

const fmt = (p: LatLng) => `${p.lat.toFixed(6)},${p.lng.toFixed(6)}`;

export function legUrl(tripId: string, plan: LegPlan): string {
  const q = new URLSearchParams({ from: fmt(plan.from), to: fmt(plan.to), mode: plan.mode });
  if (plan.arrive) q.set("arrive", plan.arrive);
  else if (plan.depart) q.set("depart", plan.depart);
  return `/api/trips/${tripId}/route?${q}`;
}

/** Opens the leg in Google Maps (the app on phones). Free, no key. */
export function googleMapsUrl(plan: Pick<LegPlan, "from" | "to" | "mode">): string {
  const travelmode = { walk: "walking", transit: "transit", car: "driving" }[plan.mode];
  const q = new URLSearchParams({ api: "1", origin: fmt(plan.from), destination: fmt(plan.to), travelmode });
  return `https://www.google.com/maps/dir/?${q}`;
}

/** Opens the leg in Apple Maps. */
export function appleMapsUrl(plan: Pick<LegPlan, "from" | "to" | "mode">): string {
  const dirflg = { walk: "w", transit: "r", car: "d" }[plan.mode];
  const q = new URLSearchParams({ saddr: fmt(plan.from), daddr: fmt(plan.to), dirflg });
  return `https://maps.apple.com/?${q}`;
}

// --- A small shared store: every leg is fetched once per page load, and kept in localStorage so
// the day's legs still show without a connection.

const STORAGE_PREFIX = "leg:v1:";
const states = new Map<string, LegState>();
const listeners = new Set<() => void>();
let version = 0;

function setState(url: string, s: LegState) {
  states.set(url, s);
  version += 1;
  listeners.forEach((l) => l());
  if (s.status === "ok" || s.status === "none") {
    try {
      localStorage.setItem(STORAGE_PREFIX + url, JSON.stringify(s));
    } catch {
      // Storage full or blocked: the leg is just fetched again next time.
    }
  }
}

function readStored(url: string): LegState | null {
  try {
    const raw = localStorage.getItem(STORAGE_PREFIX + url);
    return raw ? (JSON.parse(raw) as LegState) : null;
  } catch {
    return null;
  }
}

async function load(url: string) {
  setState(url, { status: "loading" });
  try {
    const res = await fetch(url);
    const body = (await res.json().catch(() => ({}))) as { leg?: RouteLeg | null; error?: string };
    if (!res.ok) return setState(url, { status: "error", message: body.error });
    setState(url, body.leg ? { status: "ok", leg: body.leg } : { status: "none" });
  } catch {
    setState(url, { status: "error", offline: true });
  }
}

function ensure(url: string) {
  if (states.has(url)) return;
  const stored = readStored(url);
  if (stored) setState(url, stored);
  else void load(url);
}

/** Fetches a leg again after an error. */
export function retryLeg(url: string) {
  void load(url);
}

const subscribe = (cb: () => void) => {
  listeners.add(cb);
  return () => listeners.delete(cb);
};

/** The route of each planned leg, keyed by the stop it arrives at. */
export function useDayLegs(tripId: string, plans: LegPlan[]): Map<string, { plan: LegPlan; url: string; state: LegState }> {
  const v = useSyncExternalStore(subscribe, () => version, () => 0);
  useEffect(() => {
    plans.forEach((p) => ensure(legUrl(tripId, p)));
  }, [tripId, plans]);
  return useMemo(() => {
    void v;
    return new Map(plans.map((plan) => {
      const url = legUrl(tripId, plan);
      return [plan.toItemId, { plan, url, state: states.get(url) ?? { status: "loading" as const } }];
    }));
  }, [tripId, plans, v]);
}
