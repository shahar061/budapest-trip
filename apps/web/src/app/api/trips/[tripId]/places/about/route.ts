import { getTranslations } from "next-intl/server";
import { isLocale } from "@/i18n/locales";
import { claimMapCall } from "@/lib/map-limits";
import { ABOUT_BATCH, ABOUT_ESTIMATE_USD, describePlaces, type PlaceToDescribe } from "@/lib/places/about";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";
import { findTrip, tripStops } from "@/lib/trip";

export const maxDuration = 60;

const err = (status: number, message: string, code?: string) => Response.json({ error: message, code }, { status });

/**
 * POST { locale }: writes a sentence or two about places in the trip's pool that have none in that
 * language yet, up to ABOUT_BATCH of them. Answers how many were handled and how many are left, so
 * the app calls again until none are.
 *
 * The places go to outside AI, so the caller must have agreed to that first (403 "ai_permission").
 * Counted per person, and paid from the same monthly cap as imports.
 */
export async function POST(request: Request, ctx: RouteContext<"/api/trips/[tripId]/places/about">) {
  const t = await getTranslations("errors");
  const supabase = await createClient();
  const { data: claims } = await supabase.auth.getClaims();
  const userId = claims?.claims?.sub;
  if (!userId) return err(401, t("signIn"));
  // Read with the user's client, as is everything below but the writes: RLS proves membership.
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, t("tripNotFound"));
  const locale = ((await request.json().catch(() => null)) as { locale?: string } | null)?.locale;
  if (!isLocale(locale)) return err(400, t("badRequest"));

  const failed = (what: string, message: string) => {
    console.error("place descriptions failed", { tripId: trip.id, what, error: message });
    return err(502, t("somethingWrong"));
  };

  const settings = await supabase.from("user_settings").select("ai_places_allowed_at").eq("user_id", userId).maybeSingle();
  if (settings.error) return failed("permission", settings.error.message);
  if (!settings.data?.ai_places_allowed_at) return err(403, t("aiPermission"), "ai_permission");

  const [places, written, finds] = await Promise.all([
    supabase.from("places").select("id, name, category, address").eq("trip_id", trip.id).order("created_at", { ascending: false }),
    supabase.from("place_about").select("place_id").eq("trip_id", trip.id).eq("locale", locale),
    supabase.from("video_place_candidates").select("place_id, quote").eq("trip_id", trip.id).eq("status", "accepted").not("place_id", "is", null),
  ]);
  const readError = places.error ?? written.error ?? finds.error;
  if (readError) return failed("read", readError.message);

  const done = new Set(written.data!.map((r) => r.place_id));
  const missing = places.data!.filter((p) => !done.has(p.id));
  if (!missing.length) return Response.json({ handled: 0, left: 0 });
  const batch: PlaceToDescribe[] = missing.slice(0, ABOUT_BATCH).map((p) => ({
    ...p,
    quotes: finds.data!.filter((f) => f.place_id === p.id && f.quote).map((f) => f.quote as string),
  }));

  const admin = createAdminClient();
  let costId: string | null;
  try {
    if ((await claimMapCall(supabase, "describe")) !== "ok") return err(429, t("tooManyRequests"), "describe_limit");
    const claim = await admin.rpc("claim_ai_cost", { p_estimate: ABOUT_ESTIMATE_USD });
    if (claim.error) throw new Error(claim.error.message);
    costId = claim.data as string | null;
  } catch (e) {
    return failed("claim", (e as Error).message);
  }
  if (!costId) return err(503, t("somethingWrong"), "describe_limit");

  let usd: number | null = null;
  let about: Map<string, string | null>;
  try {
    about = await describePlaces({ places: batch, cities: tripStops(trip).map((s) => s.destination), locale, onCost: (v) => (usd = v) });
  } catch (e) {
    return failed("model", (e as Error).message);
  } finally {
    if (usd !== null) {
      const { error } = await admin.rpc("settle_import_cost", { p_cost: costId, p_usd: usd });
      if (error) console.error("settle description cost failed", { costId, usd, error: error.message });
    }
  }

  // One by one: a place deleted meanwhile must not lose the others.
  const saved = await Promise.all(
    [...about].map(([place_id, text]) => admin.from("place_about").upsert({ place_id, trip_id: trip.id, locale, about: text })),
  );
  const handled = saved.filter((s) => !s.error).length;
  const saveError = saved.find((s) => s.error)?.error;
  if (saveError) console.error("place descriptions not saved", { tripId: trip.id, error: saveError.message });
  console.info("place descriptions", { tripId: trip.id, locale, asked: batch.length, handled, usd });
  return Response.json({ handled, left: missing.length - handled });
}
