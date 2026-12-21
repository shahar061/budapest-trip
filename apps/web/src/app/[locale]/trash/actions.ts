"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

/** What a delete, leave or restore form shows after a failed try. */
export type TrashState = { failed: boolean };

/**
 * Moves the trip to "Recently deleted" (delete_trip refuses anyone but its creator), then opens
 * that page, where it can be restored right away.
 */
export async function deleteTrip(tripId: string): Promise<TrashState> {
  const supabase = await createClient();
  const { error } = await supabase.rpc("delete_trip", { p_trip: tripId });
  if (error) {
    console.error("delete_trip failed", { tripId, error: error.message });
    return { failed: true };
  }
  revalidatePath("/", "layout");
  redirect(`/trash?deleted=${tripId}`);
}

/** Takes the signed-in user out of the trip. It stays for everyone else. */
export async function leaveTrip(tripId: string): Promise<TrashState> {
  const supabase = await createClient();
  const { error } = await supabase.rpc("leave_trip", { p_trip: tripId });
  if (error) {
    console.error("leave_trip failed", { tripId, error: error.message });
    return { failed: true };
  }
  revalidatePath("/", "layout");
  redirect("/");
}

/** Brings a deleted trip back for everyone in it and opens it. */
export async function restoreTrip(tripId: string): Promise<TrashState> {
  const supabase = await createClient();
  const { error } = await supabase.rpc("restore_trip", { p_trip: tripId });
  if (error) {
    console.error("restore_trip failed", { tripId, error: error.message });
    return { failed: true };
  }
  revalidatePath("/", "layout");
  redirect(`/t/${tripId}`);
}
