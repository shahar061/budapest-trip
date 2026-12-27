import { createClient } from "@/lib/supabase/server";
import { findTrip, tripStops } from "@/lib/trip";
import { claimMapCall } from "@/lib/map-limits";
import type { PlaceMatch } from "@/lib/places/matcher";
import { hereDiscover, hereGeocode, withinKm, type SearchService } from "@/lib/places/here-search";

const err = (status: number, message: string, code?: string) => Response.json({ error: message, code }, { status });

/** How far from the trip's cities an address may be: past the airport, not another country. */
const MAX_KM = 100;

type Step = { service: SearchService; find: () => Promise<PlaceMatch[]> };

/**
 * GET ?q=<text>&stop=<index>&by=name|address: places matching a hotel's name or address near one
 * of the trip's cities (the hotel form's search). Members only: the trip is read with the user's
 * own client (RLS).
 *
 * Names go to HERE Discover first (it knows hotels, apartments and venues), then to HERE Geocode as
 * typed and with the city added. Addresses go to Geocode first, which is good at them and has far
 * more free calls. Both are counted per person and for the whole app (see lib/map-limits.ts).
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
  const apiKey = process.env.HERE_API_KEY;
  if (!apiKey) return err(503, "החיפוש עוד לא הוגדר (חסר HERE_API_KEY).");

  const discover = () => hereDiscover(q, near, apiKey);
  const geocode = (text: string) => async (): Promise<PlaceMatch[]> => {
    const centres = stops.length ? stops : [near];
    return (await hereGeocode(text, near, apiKey)).filter((r) => withinKm(r, centres, MAX_KM));
  };
  const withCity = stop && !q.toLowerCase().includes(stop.destination.toLowerCase()) ? `${q}, ${stop.destination}` : null;
  const byName: Step = { service: "search", find: discover };
  const byAddress: Step[] = [q, withCity].flatMap((text) => (text ? [{ service: "geocode", find: geocode(text) }] : []));
  const steps = by === "address" ? [...byAddress, byName] : [byName, ...byAddress];

  let answered = false;
  let refused: "person" | "app" | null = null;
  const failures: string[] = [];
  for (const { service, find } of steps) {
    try {
      const claim = await claimMapCall(supabase, service);
      if (claim !== "ok") {
        // The person's own limit is the one they can understand, so it wins.
        refused = refused === "person" ? refused : claim;
        continue;
      }
      const results = await find();
      if (results.length) return Response.json({ results });
      answered = true;
    } catch (e) {
      failures.push((e as Error).message);
    }
  }
  if (failures.length) console.error("place search failed", { tripId: trip.id, by, failures });
  // "Nothing found" only when somebody looked.
  if (answered) return Response.json({ results: [] });
  if (refused === "person") {
    return err(429, "הגעתם למגבלת החיפושים שלכם. אפשר להדביק קישור מגוגל מפות, או לנסות שוב מחר.", "search_limit_person");
  }
  if (refused === "app") {
    return err(429, "החיפושים באפליקציה נגמרו לחודש הזה. אפשר להדביק קישור מגוגל מפות.", "search_limit_app");
  }
  return err(502, "החיפוש נכשל. נסו שוב עוד רגע.");
}
