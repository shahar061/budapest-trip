import { NextResponse, type NextRequest } from "next/server";
import { createAdminClient } from "@/lib/supabase/admin";
import { purgeTrip } from "@/lib/trips/purge";

export const maxDuration = 300;

/**
 * Daily cleanup (vercel.json crons): deletes for good the trips deleted more than 30 days ago, with
 * their files, and usage records older than 13 months. What fails is left for the next run.
 *
 * Vercel calls it with `Authorization: Bearer $CRON_SECRET`; without that secret set, it refuses.
 */
export async function GET(request: NextRequest) {
  const secret = process.env.CRON_SECRET;
  if (!secret || request.headers.get("authorization") !== `Bearer ${secret}`) {
    return NextResponse.json({ error: "unauthorized" }, { status: 401 });
  }

  const admin = createAdminClient();
  const usage = await admin.rpc("purge_usage");
  if (usage.error) console.error("purge: usage failed", { error: usage.error.message });

  const { data: trips, error } = await admin.rpc("trips_to_purge");
  if (error) {
    console.error("purge: list trips failed", { error: error.message });
    return NextResponse.json({ error: "list failed" }, { status: 500 });
  }

  const purged: string[] = [];
  const failed: string[] = [];
  const deletedBefore = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000);
  for (const { id } of (trips ?? []) as { id: string }[]) {
    try {
      await purgeTrip(admin, id, deletedBefore);
      purged.push(id);
    } catch (e) {
      console.error("purge: trip failed", { tripId: id, error: (e as Error).message });
      failed.push(id);
    }
  }
  console.info("purge: done", { purged: purged.length, failed });
  return NextResponse.json({ purged: purged.length, failed: failed.length });
}
