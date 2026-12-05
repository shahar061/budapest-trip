"use server";

import { ratesDateSchema, type RatesToHome } from "@trip/core";
import { budapestToday } from "@/lib/days";
import { getRatesToHome } from "@/lib/expenses/rates";
import { createClient } from "@/lib/supabase/server";

/** Exchange rates to ILS for the day an expense was spent (today's for a future day). Null if unavailable. */
export async function ratesFor(date: string): Promise<RatesToHome | null> {
  const parsed = ratesDateSchema.safeParse(date);
  if (!parsed.success) return null;
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims) return null;
  const today = budapestToday();
  const day = parsed.data > today ? today : parsed.data;
  try {
    return await getRatesToHome(day);
  } catch (err) {
    console.error("load exchange rates failed", { date: day, error: (err as Error).message });
    return null;
  }
}
