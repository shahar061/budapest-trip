import { NextResponse, type NextRequest } from "next/server";
import { createAdminClient } from "@/lib/supabase/admin";

export const maxDuration = 300;

/** Storage takes at most this many paths per remove call. */
const REMOVE_BATCH = 100;

/**
 * Daily cleanup (vercel.json crons): deletes for good the trips deleted more than 30 days ago.
 * Their files go first, through the Storage API, since Supabase refuses SQL deletes from storage;
 * then the trip row, which cascades to every table that belongs to it. A trip whose files fail is
 * left for the next run, so no file is ever orphaned.
 *
 * Vercel calls it with `Authorization: Bearer $CRON_SECRET`; without that secret set, it refuses.
 */
export async function GET(request: NextRequest) {
  const secret = process.env.CRON_SECRET;
  if (!secret || request.headers.get("authorization") !== `Bearer ${secret}`) {
    return NextResponse.json({ error: "unauthorized" }, { status: 401 });
  }

  const admin = createAdminClient();
  const { data: trips, error } = await admin.rpc("trips_to_purge");
  if (error) {
    console.error("purge: list trips failed", { error: error.message });
    return NextResponse.json({ error: "list failed" }, { status: 500 });
  }

  const purged: string[] = [];
  const failed: string[] = [];
  for (const { id } of (trips ?? []) as { id: string }[]) {
    if (await purgeTrip(admin, id)) purged.push(id);
    else failed.push(id);
  }
  console.info("purge: done", { purged: purged.length, failed });
  return NextResponse.json({ purged: purged.length, failed: failed.length });
}

async function purgeTrip(admin: ReturnType<typeof createAdminClient>, tripId: string): Promise<boolean> {
  const { data: files, error } = await admin.rpc("trip_storage_files", { p_trip: tripId });
  if (error) {
    console.error("purge: list files failed", { tripId, error: error.message });
    return false;
  }
  const byBucket = new Map<string, string[]>();
  for (const f of (files ?? []) as { bucket_id: string; name: string }[]) {
    byBucket.set(f.bucket_id, [...(byBucket.get(f.bucket_id) ?? []), f.name]);
  }
  for (const [bucket, names] of byBucket) {
    for (let i = 0; i < names.length; i += REMOVE_BATCH) {
      const { error: removeError } = await admin.storage.from(bucket).remove(names.slice(i, i + REMOVE_BATCH));
      if (removeError) {
        console.error("purge: remove files failed", { tripId, bucket, error: removeError.message });
        return false;
      }
    }
  }
  // The filter on deleted_at keeps a trip that was restored meanwhile.
  const { error: deleteError } = await admin
    .from("trips")
    .delete()
    .eq("id", tripId)
    .lte("deleted_at", new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString());
  if (deleteError) {
    console.error("purge: delete trip failed", { tripId, error: deleteError.message });
    return false;
  }
  return true;
}
