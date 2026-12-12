import { findTrip, tripStops } from "@/lib/trip";
import { searchPlaces } from "@/lib/places/matcher";

const err = (status: number, message: string) => Response.json({ error: message }, { status });

/**
 * GET ?q=<name>&stop=<index>: map entries matching a typed name, near one of the trip's cities
 * (the hotel form's search). Members only: the trip is read with the user's own client (RLS).
 */
export async function GET(request: Request, ctx: RouteContext<"/api/trips/[tripId]/places/search">) {
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, "לא נמצא טיול.");
  const params = new URL(request.url).searchParams;
  const q = (params.get("q") ?? "").trim();
  if (q.length < 2 || q.length > 200) return err(400, "בקשה לא תקינה.");
  const stops = tripStops(trip);
  const i = Number(params.get("stop"));
  const stop = Number.isInteger(i) && stops[i] ? stops[i] : null;
  const area = stop
    ? { countryCode: stop.countryCode || null, bbox: stop.bbox }
    : { countryCode: [...new Set(stops.map((s) => s.countryCode).filter(Boolean))].join(",") || null, bbox: trip.bbox };
  try {
    return Response.json({ results: await searchPlaces(q, area) });
  } catch (e) {
    console.error("place search failed", { tripId: trip.id, error: (e as Error).message });
    return err(502, "החיפוש לא זמין כרגע. אפשר לסמן על המפה.");
  }
}
