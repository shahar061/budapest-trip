import { legQuerySchema, type LegQuery, type RouteLeg } from "@trip/core";
import { createClient } from "@/lib/supabase/server";
import { findTrip } from "@/lib/trip";
import { RoutingError, fetchHereLeg } from "@/lib/routes/here";

const err = (status: number, message: string) => Response.json({ error: message }, { status });

/** A cached answer older than this is fetched again (timetables change). */
const MAX_AGE_DAYS = 30;

/** Cache key: mode, coordinates to about a metre, and for transit the requested time. */
function cacheKey(q: LegQuery): string {
  const p = (v: { lat: number; lng: number }) => `${v.lat.toFixed(5)},${v.lng.toFixed(5)}`;
  const when = q.mode === "transit" ? (q.arrive ? `a${q.arrive}` : q.depart ? `d${q.depart}` : "now") : "";
  return `${q.mode}|${p(q.from)}|${p(q.to)}|${when}`;
}

/**
 * How to get between two stops of a trip by walk, transit or car. Members only: the trip and the
 * cache are read with the user's own client, so RLS proves membership. The HERE key stays here.
 */
export async function GET(request: Request, ctx: RouteContext<"/api/trips/[tripId]/route">) {
  const supabase = await createClient();
  const { data: claims } = await supabase.auth.getClaims();
  if (!claims?.claims?.sub) return err(401, "צריך להתחבר מחדש.");

  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, "לא נמצא טיול.");

  const parsed = legQuerySchema.safeParse(Object.fromEntries(new URL(request.url).searchParams));
  if (!parsed.success) return err(400, "בקשה לא תקינה.");
  const q = parsed.data;
  const key = cacheKey(q);

  const since = new Date(Date.now() - MAX_AGE_DAYS * 86_400_000).toISOString();
  const { data: cached } = await supabase
    .from("route_legs")
    .select("leg")
    .eq("trip_id", trip.id)
    .eq("key", key)
    .gte("created_at", since)
    .maybeSingle();
  if (cached) return Response.json({ leg: cached.leg as RouteLeg | null });

  const apiKey = process.env.HERE_API_KEY;
  if (!apiKey) return err(503, "ניווט עוד לא הוגדר (חסר HERE_API_KEY).");

  // Counted before the call and refused past 90% of HERE's free monthly amount (see the
  // route_usage migration), so the account never goes over the free tier. Fails closed.
  const service = q.mode === "transit" ? "transit" : "routing";
  const { data: allowed, error: quotaError } = await supabase.rpc("claim_route_call", { p_service: service });
  if (quotaError) {
    console.error("route quota check failed", { tripId: trip.id, error: quotaError.message });
    return err(503, "לא הצלחנו לחשב מסלול.");
  }
  if (!allowed) {
    return err(429, "הגענו למכסת המסלולים החינמית של החודש. אפשר עדיין לנווט בגוגל מפות.");
  }

  let leg: RouteLeg | null;
  try {
    leg = await fetchHereLeg(q, apiKey);
  } catch (e) {
    const status = e instanceof RoutingError ? e.status : 502;
    console.error("route fetch failed", { tripId: trip.id, mode: q.mode, error: (e as Error).message });
    return err(status, status === 429 ? "יותר מדי בקשות. נסו שוב עוד רגע." : "לא הצלחנו לחשב מסלול.");
  }

  // "No route" is cached too, so a city without transit data is not asked again on every visit.
  const { error } = await supabase
    .from("route_legs")
    .upsert({ trip_id: trip.id, key, leg, created_at: new Date().toISOString() });
  if (error) console.error("route cache write failed", { tripId: trip.id, error: error.message });
  return Response.json({ leg });
}
