import type { Stay, TripStop } from "@trip/core";
import { dayLabel } from "@/lib/days";

/** One colour per city on the trip's route, in order. */
const CITY_COLORS = ["#2348E0", "#0B8A82", "#7A3FC4", "#D1401F", "#9A5B00", "#B02E8A"] as const;

export function cityColor(stopIndex: number | null): string {
  return stopIndex == null ? "#586283" : CITY_COLORS[stopIndex % CITY_COLORS.length];
}

export function cityName(stops: TripStop[], stopIndex: number | null): string | null {
  return stopIndex != null && stops[stopIndex] ? stops[stopIndex].destination : null;
}

/** "א׳ 27.12" */
export function shortDay(iso: string): string {
  const l = dayLabel(iso);
  return `${l.weekday} ${l.full}`;
}

export const hhmm = (t: string | null) => (t ? t.slice(0, 5) : null);

/** Google Maps link for a hotel: its point when known, else its name and address. */
export function mapsHref(s: Pick<Stay, "name" | "address" | "lat" | "lng">): string {
  const q = s.lat != null && s.lng != null ? `${s.lat},${s.lng}` : [s.name, s.address].filter(Boolean).join(", ");
  return `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(q)}`;
}
