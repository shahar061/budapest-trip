import { NextResponse, type NextRequest } from "next/server";
import { alertNewReports } from "@/lib/reports/alert";

export const maxDuration = 60;

/**
 * Daily (vercel.json crons): emails about reports whose alert didn't go out when they were made.
 * Vercel calls it with `Authorization: Bearer $CRON_SECRET`; without that secret set, it refuses.
 */
export async function GET(request: NextRequest) {
  const secret = process.env.CRON_SECRET;
  if (!secret || request.headers.get("authorization") !== `Bearer ${secret}`) {
    return NextResponse.json({ error: "unauthorized" }, { status: 401 });
  }
  try {
    return NextResponse.json({ alerted: await alertNewReports() });
  } catch (e) {
    console.error("report alert failed", { error: (e as Error).message });
    return NextResponse.json({ error: "alert failed" }, { status: 500 });
  }
}
