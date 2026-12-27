"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export type AnswerState = { failed: boolean };

/** Joins the trip and opens it, or declines the invitation. */
export async function answerInvitation(tripId: string, _prev: AnswerState, formData: FormData): Promise<AnswerState> {
  const join = formData.get("answer") === "join";
  const supabase = await createClient();
  const { error } = await supabase.rpc(join ? "accept_invite" : "decline_invite", { p_trip: tripId });
  if (error) {
    console.error("answer invitation failed", { tripId, join, error: error.message });
    return { failed: true };
  }
  revalidatePath("/", "layout");
  if (join) redirect(`/t/${tripId}`);
  return { failed: false };
}
