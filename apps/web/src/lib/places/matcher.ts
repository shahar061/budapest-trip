import type { PlaceCategory } from "@trip/core";

/** A place name the model heard in a video, to look up on a real map. */
export type MatchQuery = { name: string; areaHint?: string; category: PlaceCategory };

/** A real map entry. Coordinates always come from here, never from the model. */
export type PlaceMatch = {
  name: string;
  address: string | null;
  lat: number;
  lng: number;
  /** Provider-prefixed id, e.g. "osm:node/123" or later "google:ChIJ…". */
  ref: string;
};

/** Swap in a Google Places matcher later by implementing this. */
export interface PlaceMatcher {
  match(query: MatchQuery): Promise<PlaceMatch | null>;
}

// Nominatim (OpenStreetMap) ---------------------------------------------------

/** Budapest's bounding box: west, north, east, south. */
const BUDAPEST_VIEWBOX = "18.92,47.62,19.34,47.35";
/** Nominatim's usage policy: an identifying User-Agent and at most one request a second. */
const USER_AGENT = "budapest-trip-planner/1.0 (personal trip app; +https://budapest-trip-three.vercel.app)";
const MIN_INTERVAL_MS = 1100;

type NominatimResult = {
  osm_type: string;
  osm_id: number;
  lat: string;
  lon: string;
  name?: string;
  display_name: string;
  address?: Record<string, string>;
};

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

/** Shared by every matcher in this process, so concurrent imports still respect the rate limit. */
let nextSlot = 0;
async function waitForSlot() {
  const now = Date.now();
  const at = Math.max(now, nextSlot);
  nextSlot = at + MIN_INTERVAL_MS;
  if (at > now) await sleep(at - now);
}

function shortAddress(r: NominatimResult): string | null {
  const a = r.address;
  if (!a) return r.display_name || null;
  const street = [a.road ?? a.pedestrian ?? a.square, a.house_number].filter(Boolean).join(" ");
  const parts = [street, a.suburb ?? a.city_district].filter(Boolean);
  return parts.length ? parts.join(", ") : r.display_name || null;
}

export class NominatimMatcher implements PlaceMatcher {
  private async search(q: string): Promise<NominatimResult | null> {
    await waitForSlot();
    const url = new URL("https://nominatim.openstreetmap.org/search");
    url.searchParams.set("q", q);
    url.searchParams.set("format", "jsonv2");
    url.searchParams.set("addressdetails", "1");
    url.searchParams.set("limit", "1");
    url.searchParams.set("countrycodes", "hu");
    url.searchParams.set("viewbox", BUDAPEST_VIEWBOX);
    url.searchParams.set("bounded", "1");
    url.searchParams.set("accept-language", "en");
    const res = await fetch(url, { headers: { "User-Agent": USER_AGENT }, signal: AbortSignal.timeout(15_000) });
    if (!res.ok) throw new Error(`nominatim HTTP ${res.status}`);
    const list = (await res.json()) as NominatimResult[];
    return list[0] ?? null;
  }

  async match({ name, areaHint }: MatchQuery): Promise<PlaceMatch | null> {
    // The bare name first (best for named venues), then with the area hint for common names.
    const queries = [name, areaHint ? `${name}, ${areaHint}` : null].filter((q): q is string => !!q);
    for (const q of queries) {
      const r = await this.search(q);
      if (r) {
        return {
          name: r.name || name,
          address: shortAddress(r),
          lat: Number(r.lat),
          lng: Number(r.lon),
          ref: `osm:${r.osm_type}/${r.osm_id}`,
        };
      }
    }
    return null;
  }
}

export function defaultMatcher(): PlaceMatcher {
  return new NominatimMatcher();
}
