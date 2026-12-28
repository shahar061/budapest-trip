"use client";

import { useTranslations } from "next-intl";
import dynamic from "next/dynamic";
import { useMemo } from "react";
import { dayColor, type ItineraryItem, type LegSection, type Place } from "@trip/core";
import { coversNight, type Stay } from "@trip/core";
import type { LegState } from "@/lib/routes/legs";
import { cityColor } from "@/lib/stays/look";
import type { MapDay, MapHome, MapPoolPlace, TripMapProps } from "./trip-map";

function MapLoading() {
  const t = useTranslations("map");
  return <div className="h-full w-full animate-pulse bg-accent-tint" aria-label={t("loading")} />;
}

/** The map, loaded in the browser only (MapLibre needs `window`). */
export const TripMapLazy = dynamic<TripMapProps>(() => import("./trip-map"), {
  ssr: false,
  loading: () => <MapLoading />,
});

/** Turns itinerary + pool into what the map draws: numbered stops per day and hollow rings for unscheduled places. */
export function useMapLayers(
  days: string[],
  visibleDays: string[],
  items: ItineraryItem[],
  places: Place[],
  showPool: boolean,
  /** Fetched legs keyed by the stop they arrive at: drawn as the real path instead of a straight line. */
  legs?: Map<string, { state: LegState }>,
): { mapDays: MapDay[]; pool: MapPoolPlace[] } {
  return useMemo(() => {
    const byId = new Map(places.map((p) => [p.id, p]));
    const scheduled = new Set(items.map((i) => i.place_id).filter(Boolean));
    const mapDays = days
      .map((day, idx) => ({ day, idx }))
      .filter(({ day }) => visibleDays.includes(day))
      .map(({ day, idx }) => {
        let n = 0;
        const stops = items
          .filter((i) => i.day === day)
          .sort((a, b) => a.sort_order - b.sort_order)
          .flatMap((i) => {
            if (i.kind === "place") n += 1; // Numbered like the schedule: notes and flights don't count.
            const p = i.place_id ? byId.get(i.place_id) : undefined;
            return p && p.lat != null && p.lng != null ? [{ id: i.id, n, name: p.name, lat: p.lat, lng: p.lng }] : [];
          });
        const paths: Record<string, LegSection[]> = {};
        for (const st of stops) {
          const l = legs?.get(st.id)?.state;
          if (l?.status === "ok" && l.leg.sections.some((x) => x.path.length > 1)) paths[st.id] = l.leg.sections;
        }
        return { day, color: dayColor(idx), stops, paths };
      });
    const pool = showPool
      ? places
          .filter((p) => !scheduled.has(p.id) && p.lat != null && p.lng != null)
          .map((p) => ({ id: p.id, name: p.name, lat: p.lat!, lng: p.lng! }))
      : [];
    return { mapDays, pool };
  }, [days, visibleDays, items, places, showPool, legs]);
}

/**
 * Hotels to pin: with `days`, only those slept in the night before or the night of one of those
 * days (so a day's map shows where it starts and ends); without, every hotel with a location.
 */
export function useMapHomes(stays: Stay[], days?: string[]): MapHome[] {
  return useMemo(
    () =>
      stays
        .filter((s) => s.kind === "hotel" && s.lat != null && s.lng != null)
        .filter((s) => !days || days.some((d) => coversNight(s, d) || s.check_out === d))
        .map((s) => ({ id: s.id, name: s.name, lat: s.lat!, lng: s.lng!, color: cityColor(s.stop_index) })),
    [stays, days],
  );
}
