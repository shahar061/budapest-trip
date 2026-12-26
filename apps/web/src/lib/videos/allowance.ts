import type { SupabaseClient } from "@supabase/supabase-js";

/** What ran out: the trip's free imports, the person's for the year, or the app's money for the month. */
export type ImportRefusal = "trip" | "person" | "app";

export type GrantedImport = { refused: null; useId: string | null; costId: string; videoDownload: boolean };
export type ImportClaim = GrantedImport | { refused: ImportRefusal };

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
  app: "הייבואים באפליקציה נגמרו לחודש הזה. הם יחזרו ב-1 בחודש הבא, ובינתיים אפשר להוסיף מקומות ידנית.",
};

/** The counting lives in SQL (import_limits and import_spend migrations). `admin` is the service-role client. */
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
 * Takes one import from the allowance, and sets money aside for it, before a run starts. `useId`
 * is null on an unlimited trip. Throws when the database can't answer, so nothing runs uncounted.
 */
export async function claimImport(
  admin: SupabaseClient,
  tripId: string,
  userId: string,
): Promise<ImportClaim> {
  const { data, error } = await admin
    .rpc("claim_import", { p_trip: tripId, p_user: userId })
    .single<{ use_id: string | null; refused: ImportRefusal | null; cost_id: string | null; video_download: boolean | null }>();
  if (error) throw new Error(`claim_import: ${error.message}`);
  if (data.refused) return { refused: data.refused };
  if (!data.cost_id) throw new Error("claim_import: no cost row (is the import_spend migration applied?)");
  return { refused: null, useId: data.use_id, costId: data.cost_id, videoDownload: data.video_download === true };
}

/**
 * Settles a claimed import: one that failed is given back to the trip and the person, but what it
 * spent (`usd`) stays counted against the month.
 */
export async function finishImport(admin: SupabaseClient, claim: GrantedImport, ok: boolean, usd: number): Promise<void> {
  const { useId, costId } = claim;
  const { error: costError } = await admin.rpc("settle_import_cost", { p_cost: costId, p_usd: usd });
  if (costError) console.error("settle import cost failed", { costId, usd, error: costError.message });
  if (!useId) return;
  const { error } = await admin.rpc("finish_import", { p_use: useId, p_ok: ok });
  if (error) console.error("finish import failed", { useId, ok, error: error.message });
}
