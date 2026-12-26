import { createAdminClient } from "@/lib/supabase/admin";

export function allowedEmails(): string[] {
  return (process.env.ALLOWED_EMAILS ?? "")
    .split(",")
    .map((e) => e.trim().toLowerCase())
    .filter(Boolean);
}

/** auth.admin.listUsers caps a page at 1000 users. */
const USERS_PAGE = 1000;

/**
 * Whether `email` was invited to a trip or already belongs to one, so a new companion can sign in
 * without an ALLOWED_EMAILS edit and a redeploy. Uses the service role: the caller is signed out.
 * Fails closed: an error or a missing service-role key answers false.
 */
export async function isTripCompanion(email: string): Promise<boolean> {
  try {
    const admin = createAdminClient();

    const invite = await admin.from("trip_invites").select("trip_id").eq("email", email).limit(1);
    if (invite.error) throw invite.error;
    if (invite.data.length > 0) return true;

    // A member's email lives only in auth.users, and the admin API has no lookup by email.
    for (let page = 1; ; page++) {
      const { data, error } = await admin.auth.admin.listUsers({ page, perPage: USERS_PAGE });
      if (error) throw error;
      const user = data.users.find((u) => u.email?.toLowerCase() === email);
      if (user) {
        const member = await admin.from("trip_members").select("trip_id").eq("user_id", user.id).is("removed_at", null).limit(1);
        if (member.error) throw member.error;
        return member.data.length > 0;
      }
      if (data.users.length < USERS_PAGE) return false;
    }
  } catch (error) {
    console.error("companion check failed", { error: error instanceof Error ? error.message : error });
    return false;
  }
}

/** Whether `email` may sign in: listed in ALLOWED_EMAILS, or invited to or on a trip. */
export async function maySignIn(email: string): Promise<boolean> {
  return allowedEmails().includes(email) || (await isTripCompanion(email));
}

/**
 * Whether imports may run for this trip. They spend paid credits (OpenRouter, Apify), and anyone
 * with a Google or Apple account can sign in natively and create a trip, so only trips organized
 * by someone in ALLOWED_EMAILS or on a paid or free plan get them. Everyone on such a trip can
 * import, and someone on a plan can import on any trip of theirs. Fails closed.
 */
export async function mayImport(tripId: string, userId: string): Promise<boolean> {
  try {
    const admin = createAdminClient();
    const trip = await admin.from("trips").select("created_by").eq("id", tripId).single();
    if (trip.error) throw trip.error;
    for (const id of new Set([userId, trip.data.created_by])) {
      const plan = await admin.rpc("has_plan", { p_user: id });
      if (plan.error) throw plan.error;
      if (plan.data) return true;
    }
    const organizer = await admin.auth.admin.getUserById(trip.data.created_by);
    if (organizer.error) throw organizer.error;
    const { email, email_confirmed_at } = organizer.data.user;
    return !!email && !!email_confirmed_at && allowedEmails().includes(email.toLowerCase());
  } catch (error) {
    console.error("import access check failed", { tripId, error: error instanceof Error ? error.message : error });
    return false;
  }
}
