import { z } from "zod";

/** How to get from one stop to the next. Matches the check on `itinerary_items.travel_mode`. */
export const TRAVEL_MODES = { walk: "הליכה", transit: "תחבורה ציבורית", car: "רכב" } as const;
export type TravelMode = keyof typeof TRAVEL_MODES;
export const travelModeSchema = z.enum(["walk", "transit", "car"]);

/** Short labels for the mode picker. */
export const TRAVEL_MODE_SHORT: Record<TravelMode, string> = { walk: "הליכה", transit: "תחב״צ", car: "רכב" };

/** One part of a leg: a walk, a ride on one line, or a drive. `path` is [lng, lat] pairs for the map. */
export type LegSection = {
  kind: "walk" | "transit" | "car";
  durationSec: number;
  lengthM: number | null;
  from: string | null;
  to: string | null;
  /** Local time at the place, ISO 8601 with offset. */
  departure: string | null;
  arrival: string | null;
  line: { name: string; headsign: string | null; mode: string; color: string | null; textColor: string | null } | null;
  /** Stops ridden on a transit section. */
  stops: number | null;
  path: [number, number][];
};

/** A route between two stops as the app shows it. */
export type RouteLeg = {
  mode: TravelMode;
  durationSec: number;
  lengthM: number | null;
  departure: string | null;
  arrival: string | null;
  sections: LegSection[];
  /** Data credits the provider asks to show next to transit results. */
  attributions: { text: string; href: string | null }[];
};

const latLng = z
  .string()
  .regex(/^-?\d{1,2}(\.\d+)?,-?\d{1,3}(\.\d+)?$/)
  .transform((v) => {
    const [lat, lng] = v.split(",").map(Number);
    return { lat, lng };
  })
  .refine((p) => Math.abs(p.lat) <= 90 && Math.abs(p.lng) <= 180);

/** Query of GET /api/trips/[tripId]/route. `depart` or `arrive` only matter for transit. */
export const legQuerySchema = z.object({
  from: latLng,
  to: latLng,
  mode: travelModeSchema,
  depart: z.iso.datetime({ offset: true }).optional(),
  arrive: z.iso.datetime({ offset: true }).optional(),
});
export type LegQuery = z.infer<typeof legQuerySchema>;

/** Straight-line distance in metres. */
export function distanceMeters(a: { lat: number; lng: number }, b: { lat: number; lng: number }): number {
  const rad = Math.PI / 180;
  const dLat = (b.lat - a.lat) * rad;
  const dLng = (b.lng - a.lng) * rad;
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(a.lat * rad) * Math.cos(b.lat * rad) * Math.sin(dLng / 2) ** 2;
  return 2 * 6371000 * Math.asin(Math.sqrt(h));
}

/** Up to this straight-line distance the app suggests walking; beyond it, transit. */
export const WALK_SUGGEST_METERS = 1200;
