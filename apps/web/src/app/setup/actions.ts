"use server";

import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export type SetupState = { message?: string };

/** Creates the trip (the caller becomes its first member) and invites the partner by email. */
export async function createTrip(_prev: SetupState, formData: FormData): Promise<SetupState> {
  const name = String(formData.get("name") ?? "").trim();
  const start = String(formData.get("start") ?? "");
  const end = String(formData.get("end") ?? "");
  const partner = String(formData.get("partner") ?? "").trim().toLowerCase();

  if (!name || !start || !end) return { message: "צריך שם ותאריכים." };
  if (end < start) return { message: "תאריך החזרה לפני תאריך היציאה." };

  const supabase = await createClient();
  const { data: tripId, error } = await supabase.rpc("create_trip", { p_name: name, p_start: start, p_end: end });
  if (error || !tripId) {
    console.error("create_trip failed", { error: error?.message });
    return { message: "לא הצלחנו ליצור את הטיול. נסו שוב." };
  }

  if (partner) {
    const { error: inviteError } = await supabase.rpc("invite_to_trip", { p_trip: tripId, p_email: partner });
    if (inviteError) console.error("invite failed", { tripId, error: inviteError.message });
  }
  redirect("/");
}
