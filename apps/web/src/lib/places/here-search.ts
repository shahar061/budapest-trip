import type { SupabaseClient } from "@supabase/supabase-js";
import type { MatchQuery, PlaceMatch, PlaceMatcher } from "@/lib/places/matcher";

/** HERE Geocoding & Search v7, Discover: free text ("Premier Inn London City") near a point. */
const DISCOVER_URL = "https://discover.search.hereapi.com/v1/discover";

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

/** Up to `limit` places matching `q`, ranked around `near` (the trip city's centre). */
export async function hereDiscover(
  q: string,
  near: { lat: number; lng: number },
  apiKey: string,
  opts: { limit?: number } = {},
): Promise<PlaceMatch[]> {
  const params = new URLSearchParams({
    q,
    at: `${near.lat.toFixed(5)},${near.lng.toFixed(5)}`,
    limit: String(opts.limit ?? 6),
    lang: "en",
    apiKey,
  });
  const res = await fetch(`${DISCOVER_URL}?${params}`, { signal: AbortSignal.timeout(8_000) });
  if (!res.ok) throw new Error(`here discover HTTP ${res.status}`);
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

// Import matching --------------------------------------------------------------


/** One of the trip's cities: its centre, and its box (west, south, east, north) when known. */
export type MatchStop = { destination: string; lat: number; lng: number; bbox: number[] | null };

/** Same cap as claim_route_call('search') in supabase/migrations/20261217000000_search_usage.sql. */
const SEARCH_CAP = 5000;

/**
 * Counts one HERE search for a background job, which has no signed-in user for
 * claim_route_call(). Uses the service role client on the same route_usage row, so imports and the
 * search box share one monthly cap. Not atomic like the SQL function, but imports run one place at
 * a time, so at worst a few calls go over in a race.
 */
export async function claimSearchAsService(admin: SupabaseClient): Promise<boolean> {
  const month = new Date().toISOString().slice(0, 7) + "-01";
  const { data, error } = await admin
    .from("route_usage")
    .select("calls")
    .eq("month", month)
    .eq("service", "search")
    .maybeSingle<{ calls: number }>();
  if (error) throw new Error(`usage read: ${error.message}`);
  const used = data?.calls ?? 0;
  if (used >= SEARCH_CAP) return false;
  const { error: writeError } = await admin
    .from("route_usage")
    .upsert({ month, service: "search", calls: used + 1 }, { onConflict: "month,service" });
  if (writeError) throw new Error(`usage write: ${writeError.message}`);
  return true;
}

const KM_PER_DEG = 111;
/** How far past a city's box (in degrees, about 5 km) a match may sit: airports, outskirts. */
const BOX_MARGIN = 0.05;
/** Without a box, how far from a city's centre a match may be. */
const MAX_KM_FROM_CENTRE = 40;

function nearAnyStop(lat: number, lng: number, stops: MatchStop[]): boolean {
  return stops.some((s) => {
    if (s.bbox?.length === 4) {
      const [w, so, e, n] = s.bbox;
      return lat >= so - BOX_MARGIN && lat <= n + BOX_MARGIN && lng >= w - BOX_MARGIN && lng <= e + BOX_MARGIN;
    }
    const dLat = (lat - s.lat) * KM_PER_DEG;
    const dLng = (lng - s.lng) * KM_PER_DEG * Math.cos((s.lat * Math.PI) / 180);
    return Math.hypot(dLat, dLng) <= MAX_KM_FROM_CENTRE;
  });
}

/**
 * Finds a place named in a video or article with HERE Discover, which knows far more restaurants,
 * bars and shops than OpenStreetMap, ranked around the trip city the model's area hint names
 * (else the first). A result outside every trip city is a wrong match and is dropped. When HERE
 * has no key, the monthly cap is reached, it fails or finds nothing nearby, `fallback`
 * (OpenStreetMap) is asked instead.
 */
export class HereMatcher implements PlaceMatcher {
  constructor(
    private readonly opts: {
      apiKey: string | undefined;
      stops: MatchStop[];
      claim: () => Promise<boolean>;
      fallback: PlaceMatcher;
    },
  ) {}

  private stopFor(areaHint: string | undefined): MatchStop | null {
    const { stops } = this.opts;
    const hint = areaHint?.toLowerCase() ?? "";
    return stops.find((s) => hint && hint.includes(s.destination.toLowerCase())) ?? stops[0] ?? null;
  }

  async match(query: MatchQuery): Promise<PlaceMatch | null> {
    const { apiKey, stops, claim, fallback } = this.opts;
    const stop = this.stopFor(query.areaHint);
    if (apiKey && stop) {
      try {
        if (await claim()) {
          const results = await hereDiscover(query.name, stop, apiKey, { limit: 3 });
          const hit = results.find((r) => nearAnyStop(r.lat, r.lng, stops));
          if (hit) return hit;
        }
      } catch (e) {
        console.warn("here match failed", { name: query.name, error: (e as Error).message });
      }
    }
    return fallback.match(query);
  }
}
