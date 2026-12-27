import type { SupabaseClient } from "@supabase/supabase-js";
import type { MatchQuery, PlaceMatch, PlaceMatcher } from "@/lib/places/matcher";

/** HERE Geocoding & Search v7, Discover: free text ("Premier Inn London City") near a point. */
const DISCOVER_URL = "https://discover.search.hereapi.com/v1/discover";
/** The same API's Geocode: best at addresses, also knows some places by name. Six times the free calls. */
const GEOCODE_URL = "https://geocode.search.hereapi.com/v1/geocode";

type HereItem = {
  id?: string;
  title?: string;
  resultType?: string;
  address?: { label?: string; street?: string; houseNumber?: string; district?: string; city?: string };
  position?: { lat: number; lng: number };
};

/** Short address: street and number, district or city; else HERE's full label without the title. */
function shortAddress(i: HereItem): string | null {
  const a = i.address;
  if (!a) return null;
  const street = [a.street, a.houseNumber].filter(Boolean).join(" ");
  const parts = [street, a.district ?? a.city].filter(Boolean);
  if (parts.length) return parts.join(", ");
  return a.label ?? null;
}

type LatLng = { lat: number; lng: number };

async function ask(service: string, url: string, params: Record<string, string>): Promise<PlaceMatch[]> {
  const res = await fetch(`${url}?${new URLSearchParams(params)}`, { signal: AbortSignal.timeout(8_000) });
  if (!res.ok) throw new Error(`here ${service} HTTP ${res.status}`);
  const body = (await res.json()) as { items?: HereItem[] };
  return (body.items ?? [])
    .filter((i) => i.position && i.title)
    .map((i) => ({
      name: i.title!,
      address: shortAddress(i),
      lat: i.position!.lat,
      lng: i.position!.lng,
      ref: `here:${i.id ?? `${i.position!.lat},${i.position!.lng}`}`,
    }));
}

const at = (p: LatLng) => `${p.lat.toFixed(5)},${p.lng.toFixed(5)}`;

/** Up to `limit` places matching `q`, ranked around `near` (the trip city's centre). */
export function hereDiscover(q: string, near: LatLng, apiKey: string, opts: { limit?: number } = {}): Promise<PlaceMatch[]> {
  return ask("discover", DISCOVER_URL, { q, at: at(near), limit: String(opts.limit ?? 6), lang: "en", apiKey });
}

/** Up to `limit` addresses matching `q`, nearest to `near` first; `placesOnly` for named places alone. */
export function hereGeocode(
  q: string,
  near: LatLng,
  apiKey: string,
  opts: { limit?: number; placesOnly?: boolean } = {},
): Promise<PlaceMatch[]> {
  return ask("geocode", GEOCODE_URL, {
    q,
    at: at(near),
    limit: String(opts.limit ?? 6),
    lang: "en",
    ...(opts.placesOnly ? { types: "place" } : {}),
    apiKey,
  });
}

// Import matching --------------------------------------------------------------


/** One of the trip's cities: its centre, and its box (west, south, east, north) when known. */
export type MatchStop = { destination: string; lat: number; lng: number; bbox: number[] | null };

/** What HERE calls are counted as, in map_limits. */
export type SearchService = "search" | "geocode";

/**
 * Counts one HERE call for a background job, which has no signed-in user for claim_map_call().
 * Imports and the search box share the app's monthly limits; imports have their own per person.
 */
export async function claimAsService(admin: SupabaseClient, service: SearchService): Promise<boolean> {
  const { data, error } = await admin.rpc("claim_app_map_call", { p_service: service });
  if (error) throw new Error(`usage claim: ${error.message}`);
  return data === true;
}

const KM_PER_DEG = 111;
/** How far past a city's box (in degrees, about 5 km) a match may sit: airports, outskirts. */
const BOX_MARGIN = 0.05;
/** Without a box, how far from a city's centre a match may be. */
const MAX_KM_FROM_CENTRE = 40;

/** Kilometres between two points, near enough for city distances. */
function roughKm(a: LatLng, b: LatLng): number {
  const dLat = (a.lat - b.lat) * KM_PER_DEG;
  const dLng = (a.lng - b.lng) * KM_PER_DEG * Math.cos((b.lat * Math.PI) / 180);
  return Math.hypot(dLat, dLng);
}

/** Whether a point is within `km` of any of these. */
export function withinKm(p: LatLng, centres: LatLng[], km: number): boolean {
  return centres.some((c) => roughKm(p, c) <= km);
}

function nearAnyStop(lat: number, lng: number, stops: MatchStop[]): boolean {
  return stops.some((s) => {
    if (s.bbox?.length === 4) {
      const [w, so, e, n] = s.bbox;
      return lat >= so - BOX_MARGIN && lat <= n + BOX_MARGIN && lng >= w - BOX_MARGIN && lng <= e + BOX_MARGIN;
    }
    return roughKm({ lat, lng }, s) <= MAX_KM_FROM_CENTRE;
  });
}

/**
 * Finds a place named in a video or article with HERE Discover, ranked around the trip city the
 * model's area hint names (else the first). A result outside every trip city is a wrong match and
 * is dropped. When the month's Discover calls are used up, it fails or finds nothing nearby, HERE
 * Geocode is asked for a place of that name instead.
 */
export class HereMatcher implements PlaceMatcher {
  constructor(
    private readonly opts: {
      apiKey: string | undefined;
      stops: MatchStop[];
      claim: (service: SearchService) => Promise<boolean>;
    },
  ) {}

  private stopFor(areaHint: string | undefined): MatchStop | null {
    const { stops } = this.opts;
    const hint = areaHint?.toLowerCase() ?? "";
    return stops.find((s) => hint && hint.includes(s.destination.toLowerCase())) ?? stops[0] ?? null;
  }

  async match({ name, areaHint }: MatchQuery): Promise<PlaceMatch | null> {
    const { apiKey, stops, claim } = this.opts;
    const stop = this.stopFor(areaHint);
    if (!apiKey || !stop) return null;
    const steps = [
      { service: "search", find: () => hereDiscover(name, stop, apiKey, { limit: 3 }) },
      { service: "geocode", find: () => hereGeocode(name, stop, apiKey, { limit: 3, placesOnly: true }) },
    ] as const;
    for (const { service, find } of steps) {
      try {
        if (!(await claim(service))) continue;
        const hit = (await find()).find((r) => nearAnyStop(r.lat, r.lng, stops));
        if (hit) return hit;
      } catch (e) {
        console.warn("here match failed", { name, service, error: (e as Error).message });
      }
    }
    return null;
  }
}
