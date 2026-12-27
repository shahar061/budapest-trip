import { alertNewReports } from "@/lib/reports/alert";
import { createClient } from "@/lib/supabase/server";

export const maxDuration = 60;

/**
 * POST: the app calls this right after saving a report, so the alert goes out at once. It takes no
 * input and says nothing about reports. If it is missed or fails, the daily cron catches up.
 */
export async function POST() {
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims) return Response.json({ code: "signed_out" }, { status: 401 });
  try {
    await alertNewReports();
  } catch (e) {
    console.error("report alert failed", { error: (e as Error).message });
  }
  return Response.json({});
}
