import type { SupabaseClient } from "@supabase/supabase-js";

/** Who ran out: the trip's free imports, or the person's for the year. */
export type ImportRefusal = "trip" | "person";

export type ImportAllowance = {
  unlimited: boolean;
  tripUsed: number;
  tripLimit: number;
  personUsed: number;
  personLimit: number;
};

/** What the web app shows; the mobile app words it itself, from `code`. */
export const REFUSAL_TEXT: Record<ImportRefusal, string> = {
  trip: "ניצלתם את כל הייבואים החינמיים בטיול הזה. אפשר להמשיך להוסיף מקומות ידנית.",
  person: "ניצלתם את כל הייבואים החינמיים שלכם לשנה הזאת. אפשר להמשיך להוסיף מקומות ידנית.",
};

/** The counting lives in SQL (import_limits migration). `admin` is the service-role client. */
export async function importAllowance(admin: SupabaseClient, tripId: string, userId: string): Promise<ImportAllowance | null> {
  const { data, error } = await admin
    .rpc("import_allowance", { p_trip: tripId, p_user: userId })
    .single<{ unlimited: boolean; trip_used: number; trip_limit: number; person_used: number; person_limit: number }>();
  if (error || !data) {
    console.error("import allowance failed", { tripId, error: error?.message });
    return null;
  }
  return {
    unlimited: data.unlimited,
    tripUsed: data.trip_used,
    tripLimit: data.trip_limit,
    personUsed: data.person_used,
    personLimit: data.person_limit,
  };
}

/**
 * Takes one import from the allowance before a run starts. `useId` is null on an unlimited trip.
 * Throws when the database can't answer, so nothing runs uncounted.
 */
export async function claimImport(
  admin: SupabaseClient,
  tripId: string,
  userId: string,
): Promise<{ useId: string | null; refused: ImportRefusal | null }> {
  const { data, error } = await admin
    .rpc("claim_import", { p_trip: tripId, p_user: userId })
    .single<{ use_id: string | null; refused: ImportRefusal | null }>();
  if (error) throw new Error(`claim_import: ${error.message}`);
  return { useId: data.use_id, refused: data.refused };
}

/** Settles a claimed import: one that failed is given back. */
export async function finishImport(admin: SupabaseClient, useId: string | null, ok: boolean): Promise<void> {
  if (!useId) return;
  const { error } = await admin.rpc("finish_import", { p_use: useId, p_ok: ok });
  if (error) console.error("finish import failed", { useId, ok, error: error.message });
}
