import { cache } from "react";
import { createClient } from "@/lib/supabase/server";

/** A trip the signed-in user was invited to and hasn't answered: all they see of it before joining. */
export type Invitation = {
  trip_id: string;
  trip_name: string;
  start_date: string;
  end_date: string;
  inviter_name: string | null;
  inviter_email: string | null;
};

/** The invitations waiting for an answer, latest first. Empty on an error, so the page still opens. */
export const listInvitations = cache(async (): Promise<Invitation[]> => {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("my_invites");
  if (error) {
    console.error("my_invites failed", { error: error.message });
    return [];
  }
  return data;
});
