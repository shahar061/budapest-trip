import { createClient } from "@/lib/supabase/server";
import { findTrip, tripStops } from "@/lib/trip";
import { searchPlaces, type PlaceMatch } from "@/lib/places/matcher";
import { hereDiscover } from "@/lib/places/here-search";

const err = (status: number, message: string) => Response.json({ error: message }, { status });

/**
 * GET ?q=<text>&stop=<index>&by=name|address: places matching a hotel's name or address near one
 * of the trip's cities (the hotel form's search). Members only: the trip is read with the user's
 * own client (RLS).
 *
 * Names go to HERE Discover first (it knows far more hotels and apartments than OpenStreetMap),
 * counted against the monthly 'search' cap; then OpenStreetMap, as typed and with the city added.
 * Addresses go to OpenStreetMap first, which is good at them and free, then HERE.
 */
export async function GET(request: Request, ctx: RouteContext<"/api/trips/[tripId]/places/search">) {
  const supabase = await createClient();
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, "לא נמצא טיול.");
  const params = new URL(request.url).searchParams;
  const q = (params.get("q") ?? "").trim();
  if (q.length < 2 || q.length > 300) return err(400, "בקשה לא תקינה.");
  const by = params.get("by") === "address" ? "address" : "name";
  const stops = tripStops(trip);
  const i = Number(params.get("stop"));
  const stop = params.get("stop") !== null && Number.isInteger(i) && stops[i] ? stops[i] : null;
  const near = stop ?? { lat: trip.lat, lng: trip.lng };
  const area = stop
    ? { countryCode: stop.countryCode || null, bbox: stop.bbox }
    : { countryCode: [...new Set(stops.map((s) => s.countryCode).filter(Boolean))].join(",") || null, bbox: trip.bbox };

  const failures: string[] = [];
  const here = async (): Promise<PlaceMatch[]> => {
    const apiKey = process.env.HERE_API_KEY;
    if (!apiKey) return [];
    const { data: allowed, error } = await supabase.rpc("claim_route_call", { p_service: "search" });
    if (error || !allowed) {
      if (error) failures.push(`quota: ${error.message}`);
      return [];
    }
    try {
      return await hereDiscover(q, near, apiKey);
    } catch (e) {
      failures.push(`here: ${(e as Error).message}`);
      return [];
    }
  };
  const osm = async (text: string): Promise<PlaceMatch[]> => {
    try {
      return await searchPlaces(text, area);
    } catch (e) {
      failures.push(`osm: ${(e as Error).message}`);
      return [];
    }
  };

  const withCity = stop && !q.toLowerCase().includes(stop.destination.toLowerCase()) ? `${q}, ${stop.destination}` : null;
  const steps = by === "address"
    ? [() => osm(q), () => here()]
    : [() => here(), () => osm(q), ...(withCity ? [() => osm(withCity)] : [])];
  for (const step of steps) {
    const results = await step();
    if (results.length) return Response.json({ results });
  }
  if (failures.length) console.error("place search failed", { tripId: trip.id, by, failures });
  return Response.json({ results: [] });
}
