import type { SupabaseClient } from "@supabase/supabase-js";

/** Storage takes at most this many paths per remove call. */
const REMOVE_BATCH = 100;

export type StorageFile = { bucket_id: string; name: string };

/** Removes files through the Storage API, since Supabase refuses SQL deletes from storage. Throws on failure. */
export async function removeFiles(admin: SupabaseClient, files: StorageFile[]): Promise<void> {
  const byBucket = new Map<string, string[]>();
  for (const f of files) byBucket.set(f.bucket_id, [...(byBucket.get(f.bucket_id) ?? []), f.name]);
  for (const [bucket, names] of byBucket) {
    for (let i = 0; i < names.length; i += REMOVE_BATCH) {
      const { error } = await admin.storage.from(bucket).remove(names.slice(i, i + REMOVE_BATCH));
      if (error) throw new Error(`remove files from ${bucket}: ${error.message}`);
    }
  }
}

/**
 * Deletes for good a trip that was deleted at or before `deletedBefore`: its files first, then the
 * row, which cascades to every table that belongs to it. When the files fail the row stays for
 * another try, so no file is ever orphaned. The date keeps a trip that was restored meanwhile.
 */
export async function purgeTrip(admin: SupabaseClient, tripId: string, deletedBefore: Date): Promise<void> {
  const { data: files, error } = await admin.rpc("trip_storage_files", { p_trip: tripId });
  if (error) throw new Error(`list files: ${error.message}`);
  await removeFiles(admin, (files ?? []) as StorageFile[]);
  const { error: deleteError } = await admin
    .from("trips")
    .delete()
    .eq("id", tripId)
    .lte("deleted_at", deletedBefore.toISOString());
  if (deleteError) throw new Error(`delete trip: ${deleteError.message}`);
}
