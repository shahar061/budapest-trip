import type { SupabaseClient } from "@supabase/supabase-js";

/** What the app counts its HERE calls as, and "describe" for texts about places. The limits are in the map_limits table. */
export type MapService = "search" | "geocode" | "transit" | "routing" | "describe";

/** "person": the signed-in person has no calls left for now. "app": the app's month is used up. */
export type MapClaim = "ok" | "person" | "app";

/**
 * Counts one HERE call by the signed-in person, before it is made: HERE may be called only on
 * "ok". That keeps the app inside HERE's free amounts, and one person from using them up for
 * everyone. Throws when the count can't be read, so callers fail closed.
 */
export async function claimMapCall(supabase: SupabaseClient, service: MapService): Promise<MapClaim> {
  const { data, error } = await supabase.rpc("claim_map_call", { p_service: service });
  if (error) throw new Error(`map claim: ${error.message}`);
  return data as MapClaim;
}
