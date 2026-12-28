import { getTranslations } from "next-intl/server";
import { createClient } from "@/lib/supabase/server";
import { findTrip, tripStops } from "@/lib/trip";
import { englishName, findCoverPhoto } from "@/lib/cover";

const err = (status: number, message: string) => Response.json({ error: message }, { status });

/**
 * POST: picks an Unsplash photo of the trip's first city for the header and keeps it on the trip.
 * Body `{ "another": true }` swaps the current photo for a different one; without it, a trip that
 * already has a photo keeps it (so two phones opening a new trip at once don't both search).
 * Members only: the trip is read and updated with the user's own client (RLS).
 */
export async function POST(request: Request, ctx: RouteContext<"/api/trips/[tripId]/cover">) {
  const t = await getTranslations("errors");
  const supabase = await createClient();
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, t("tripNotFound"));
  const accessKey = process.env.UNSPLASH_ACCESS_KEY;
  if (!accessKey) return err(503, t("noPhotos"));

  const body = (await request.json().catch(() => ({}))) as { another?: unknown };
  const another = body.another === true;
  const { data: row, error: readError } = await supabase.from("trips").select("cover_photo").eq("id", trip.id).single();
  if (readError) {
    console.error("read cover failed", { tripId: trip.id, error: readError.message });
    return err(500, t("somethingWrong"));
  }
  const current = row.cover_photo as { id?: string } | null;
  if (current && !another) return Response.json({ cover: current });

  let cover;
  try {
    cover = await findCoverPhoto(await englishName(tripStops(trip)[0]), accessKey, current?.id);
  } catch (e) {
    console.error("cover search failed", { tripId: trip.id, error: (e as Error).message });
    return err(502, t("photoFailed"));
  }
  if (!cover) return Response.json({ cover: current ?? null });

  const { error } = await supabase.from("trips").update({ cover_photo: cover }).eq("id", trip.id);
  if (error) {
    console.error("save cover failed", { tripId: trip.id, error: error.message });
    return err(500, t("somethingWrong"));
  }
  return Response.json({ cover });
}
