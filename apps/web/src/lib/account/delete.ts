import type { SupabaseClient } from "@supabase/supabase-js";
import { purgeTrip, removeFiles, type StorageFile } from "@/lib/trips/purge";

/** Someone joined or left a shared trip after the person chose what happens to it. */
export class ChoicesOutdatedError extends Error {}

/** For each shared trip the user organizes: who takes it over, or null to delete it for everyone. */
export type TripChoices = Record<string, string | null>;

/**
 * Deletes a user and everything that is only theirs (see 20261227000000_delete_account.sql). The
 * user goes last, so when a step fails they can still sign in and try again; every step can be
 * repeated. Trips to delete are hidden from everyone by the first step.
 */
export async function deleteAccount(admin: SupabaseClient, userId: string, choices: TripChoices): Promise<void> {
  const prepared = await admin.rpc("prepare_account_deletion", { p_user: userId, p_choices: choices });
  if (prepared.error) {
    if (prepared.error.message.includes("choices_outdated")) throw new ChoicesOutdatedError();
    throw new Error(`prepare: ${prepared.error.message}`);
  }

  // Also the trips already in "Recently deleted": nobody is left to restore them.
  const trips = await admin.from("trips").select("id").eq("created_by", userId).not("deleted_at", "is", null);
  if (trips.error) throw new Error(`list trips: ${trips.error.message}`);
  // The database's clock set deleted_at, and may be a little ahead of this one.
  const deletedBefore = new Date(Date.now() + 60 * 60 * 1000);
  for (const { id } of trips.data) await purgeTrip(admin, id, deletedBefore);

  // What they uploaded to trips that carry on.
  const files = await admin.rpc("account_storage_files", { p_user: userId });
  if (files.error) throw new Error(`list files: ${files.error.message}`);
  await removeFiles(admin, (files.data ?? []) as StorageFile[]);
  const documents = await admin.from("documents").delete().eq("uploaded_by", userId);
  if (documents.error) throw new Error(`delete documents: ${documents.error.message}`);

  const { error } = await admin.auth.admin.deleteUser(userId);
  if (error) throw new Error(`delete user: ${error.message}`);
}
