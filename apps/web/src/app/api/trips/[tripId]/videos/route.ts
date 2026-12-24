import { after } from "next/server";
import { detectVideoPlatform, isWebLink, videoImportRequestSchema } from "@trip/core";
import { mayImport } from "@/lib/access";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";
import { findTrip } from "@/lib/trip";
import { runVideoImport } from "@/lib/videos/pipeline";

/** Download + model + map matching run after the response, inside this function's time budget. */
export const maxDuration = 300;

const err = (status: number, message: string) => Response.json({ error: message }, { status });

/**
 * Starts an import for the trip in the path: a pasted TikTok/Reels link, any other web link (read
 * as an article), pasted text, a file already uploaded to the `videos` bucket, or a retry of a
 * failed import. Pasted text with a `retryId` turns an article that couldn't be read into a text
 * import, keeping its link. The row is written with the user's own client, so RLS
 * proves trip membership before the service-role pipeline touches anything.
 */
export async function POST(request: Request, ctx: RouteContext<"/api/trips/[tripId]/videos">) {
  const supabase = await createClient();
  const { data: claims } = await supabase.auth.getClaims();
  const userId = claims?.claims?.sub;
  if (!userId) return err(401, "צריך להתחבר מחדש.");

  // Read with the user's client: a trip they are not a member of comes back as null (RLS).
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, "לא נמצא טיול.");

  const parsed = videoImportRequestSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) return err(400, "בקשה לא תקינה.");
  const body = parsed.data;
  if (!(await mayImport(trip.id))) return err(403, "ייבוא לא זמין בטיול הזה.");

  let videoId: string;
  if ("text" in body && body.retryId) {
    const { data, error } = await supabase
      .from("video_imports")
      .update({ platform: "text", transcript: body.text, status: "queued", error: null, updated_at: new Date().toISOString() })
      .eq("id", body.retryId)
      .eq("trip_id", trip.id)
      .select("id")
      .maybeSingle();
    if (error) return err(500, "לא הצלחנו לשמור את הטקסט.");
    if (!data) return err(404, "הייבוא לא נמצא.");
    videoId = data.id;
  } else if ("retryId" in body) {
    const { data: row } = await supabase
      .from("video_imports")
      .select("id, platform, storage_path")
      .eq("id", body.retryId)
      .eq("trip_id", trip.id)
      .maybeSingle();
    if (!row) return err(404, "הייבוא לא נמצא.");
    if (row.platform === "upload" && !row.storage_path) return err(409, "הקובץ כבר נמחק. העלו אותו שוב.");
    const { error } = await supabase
      .from("video_imports")
      .update({ status: "queued", error: null, updated_at: new Date().toISOString() })
      .eq("id", row.id);
    if (error) return err(500, "לא הצלחנו להתחיל מחדש.");
    videoId = row.id;
  } else {
    let insert: Record<string, unknown>;
    if ("url" in body) {
      if (!isWebLink(body.url)) return err(400, "זה לא נראה כמו קישור.");
      insert = { url: body.url.trim(), platform: detectVideoPlatform(body.url) ?? "article" };
    } else if ("text" in body) {
      insert = { platform: "text", transcript: body.text };
    } else {
      if (!body.storagePath.startsWith(`${trip.id}/`) || body.storagePath.includes("..")) {
        return err(400, "נתיב קובץ לא תקין.");
      }
      insert = { platform: "upload", storage_path: body.storagePath };
    }
    const { data, error } = await supabase
      .from("video_imports")
      .insert({ ...insert, trip_id: trip.id, created_by: userId })
      .select("id")
      .single();
    if (error || !data) {
      console.error("video import insert failed", { tripId: trip.id, error: error?.message });
      return err(500, "לא הצלחנו לשמור את הייבוא.");
    }
    videoId = data.id;
  }

  after(() => runVideoImport(createAdminClient(), videoId));
  return Response.json({ id: videoId }, { status: 202 });
}
