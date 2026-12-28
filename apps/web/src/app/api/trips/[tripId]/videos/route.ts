import { getLocale, getTranslations } from "next-intl/server";
import { after } from "next/server";
import { detectVideoPlatform, isWebLink, videoImportRequestSchema, type VideoImportRequest } from "@trip/core";
import { isLocale } from "@/i18n/locales";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";
import { findTrip } from "@/lib/trip";
import { claimImport, finishImport, importAllowance } from "@/lib/videos/allowance";
import { ImportCost } from "@/lib/videos/cost";
import { runVideoImport } from "@/lib/videos/pipeline";

/** Download + model + map matching run after the response, inside this function's time budget. */
export const maxDuration = 300;

const err = (status: number, message: string) => Response.json({ error: message }, { status });

/**
 * How many free imports are left here, for the signed-in user. `allowance` is null when the
 * count couldn't be read.
 */
export async function GET(_request: Request, ctx: RouteContext<"/api/trips/[tripId]/videos">) {
  const t = await getTranslations("errors");
  const supabase = await createClient();
  const { data: claims } = await supabase.auth.getClaims();
  const userId = claims?.claims?.sub;
  if (!userId) return err(401, t("signIn"));
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, t("tripNotFound"));
  return Response.json({ allowance: await importAllowance(createAdminClient(), trip.id, userId) });
}

/**
 * Starts an import for the trip in the path: a pasted TikTok/Reels link, any other web link (read
 * as an article), pasted text, a file already uploaded to the `videos` bucket, or a retry of a
 * failed import. Pasted text with a `retryId` turns an article that couldn't be read into a text
 * import, keeping its link. The row is written with the user's own client, so RLS
 * proves trip membership before the service-role pipeline touches anything.
 *
 * Every run, retries included, takes one of the free imports first and gives it back if it fails.
 * With none left it answers 403 with `code` "import_limit_trip" or "import_limit_person". Runs also
 * share the app's monthly spending cap: past it the answer is 503 with "import_limit_app".
 *
 * Nothing is saved or sent before the person has agreed that outside AI reads their imports. Until
 * then the answer is 403 with "ai_permission", and the app asks (Apple guideline 5.1.2(i)).
 */
export async function POST(request: Request, ctx: RouteContext<"/api/trips/[tripId]/videos">) {
  const t = await getTranslations("errors");
  const supabase = await createClient();
  const { data: claims } = await supabase.auth.getClaims();
  const userId = claims?.claims?.sub;
  if (!userId) return err(401, t("signIn"));

  // Read with the user's client: a trip they are not a member of comes back as null (RLS).
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, t("tripNotFound"));

  const parsed = videoImportRequestSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) return err(400, t("badRequest"));
  const body = parsed.data;

  // Their own permission, retries of someone else's import included. Before the claim, so a refusal
  // takes nothing from the allowance.
  const settings = await supabase.from("user_settings").select("ai_import_allowed_at, locale").eq("user_id", userId).maybeSingle();
  if (settings.error) {
    console.error("ai permission check failed", { tripId: trip.id, error: settings.error.message });
    return err(500, t("importStartFailed"));
  }
  if (!settings.data?.ai_import_allowed_at) {
    return Response.json({ error: t("aiPermission"), code: "ai_permission" }, { status: 403 });
  }

  // What they chose in Settings, or else what their browser or phone asks for.
  const locale = isLocale(settings.data.locale) ? settings.data.locale : await getLocale();

  const admin = createAdminClient();
  let claim;
  try {
    claim = await claimImport(admin, trip.id, userId);
  } catch (e) {
    console.error("import claim failed", { tripId: trip.id, error: e instanceof Error ? e.message : e });
    return err(500, t("importStartFailed"));
  }
  if (claim.refused) {
    return Response.json({ error: t(`importRefused.${claim.refused}`), code: `import_limit_${claim.refused}` }, { status: claim.refused === "app" ? 503 : 403 });
  }

  const videoId = await saveImport(supabase, trip.id, userId, body);
  if (videoId instanceof Response) {
    await finishImport(admin, claim, false, 0);
    return videoId;
  }

  after(async () => {
    const cost = new ImportCost();
    const ready = await runVideoImport(admin, videoId, { videoDownload: claim.videoDownload, cost, locale });
    await finishImport(admin, claim, ready, cost.usd);
  });
  return Response.json({ id: videoId }, { status: 202 });
}

/** Writes the import's row, new or reset for another run. Answers its id, or the error to send. */
async function saveImport(
  supabase: Awaited<ReturnType<typeof createClient>>,
  tripId: string,
  userId: string,
  body: VideoImportRequest,
): Promise<string | Response> {
  const t = await getTranslations("errors");
  if ("text" in body && body.retryId) {
    const { data, error } = await supabase
      .from("video_imports")
      .update({ platform: "text", transcript: body.text, status: "queued", error: null, updated_at: new Date().toISOString() })
      .eq("id", body.retryId)
      .eq("trip_id", tripId)
      .select("id")
      .maybeSingle();
    if (error) return err(500, t("textNotSaved"));
    if (!data) return err(404, t("importNotFound"));
    return data.id;
  } else if ("retryId" in body) {
    const { data: row } = await supabase
      .from("video_imports")
      .select("id, platform, storage_path")
      .eq("id", body.retryId)
      .eq("trip_id", tripId)
      .maybeSingle();
    if (!row) return err(404, t("importNotFound"));
    if (row.platform === "upload" && !row.storage_path) return err(409, t("fileGone"));
    const { error } = await supabase
      .from("video_imports")
      .update({ status: "queued", error: null, updated_at: new Date().toISOString() })
      .eq("id", row.id);
    if (error) return err(500, t("restartFailed"));
    return row.id;
  } else {
    let insert: Record<string, unknown>;
    if ("url" in body) {
      if (!isWebLink(body.url)) return err(400, t("notLink"));
      insert = { url: body.url.trim(), platform: detectVideoPlatform(body.url) ?? "article" };
    } else if ("text" in body) {
      insert = { platform: "text", transcript: body.text };
    } else {
      if (!body.storagePath.startsWith(`${tripId}/`) || body.storagePath.includes("..")) {
        return err(400, t("badPath"));
      }
      insert = { platform: "upload", storage_path: body.storagePath };
    }
    const { data, error } = await supabase
      .from("video_imports")
      .insert({ ...insert, trip_id: tripId, created_by: userId })
      .select("id")
      .single();
    if (error || !data) {
      console.error("video import insert failed", { tripId, error: error?.message });
      return err(500, t("importNotSaved"));
    }
    return data.id;
  }
}
