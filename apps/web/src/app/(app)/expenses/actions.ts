"use server";

import { currencySchema, ratesDateSchema, type RatesToHome } from "@trip/core";
import { tripToday } from "@/lib/days";
import { getRatesToHome } from "@/lib/expenses/rates";
import { createClient } from "@/lib/supabase/server";

/**
 * Exchange rates to the trip's home currency for the day an expense was spent (today's for a
 * future day). Null if unavailable.
 */
export async function ratesFor(date: string, home: string, currencies: string[]): Promise<RatesToHome | null> {
  const ok =
    ratesDateSchema.safeParse(date).success &&
    currencySchema.safeParse(home).success &&
    currencies.length > 0 && currencies.length <= 5 &&
    currencies.every((c) => currencySchema.safeParse(c).success);
  if (!ok) return null;
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims) return null;
  // The client already clamps to the trip's today; this only stops dates the ECB can't have yet.
  const today = tripToday("UTC");
  const day = date > today ? today : date;
  try {
    return await getRatesToHome(day, home, currencies);
  } catch (err) {
    console.error("load exchange rates failed", { date: day, home, error: (err as Error).message });
    return null;
  }
}
