import type { Stay } from "@trip/core";
import { createClient } from "@/lib/supabase/server";

const STAY_COLUMNS =
  "id, trip_id, kind, name, stop_index, address, lat, lng, check_in, check_out, check_in_time, check_out_time, confirmation, provider, url, phone, price, currency, payment, free_cancel_until, notes, created_at";

/** The trip's hotels. Before the stays migration is applied the query fails: log it and show none. */
export async function getStays(tripId: string): Promise<Stay[]> {
  const supabase = await createClient();
  const { data, error } = await supabase.from("stays").select(STAY_COLUMNS).eq("trip_id", tripId).order("check_in");
  if (error) console.error("load stays failed", { tripId, error: error.message });
  return ((data ?? []) as Stay[]).map((s) => ({ ...s, price: s.price == null ? null : Number(s.price) }));
}
