import { createClient } from "@supabase/supabase-js";

/**
 * Service-role client that bypasses RLS. Server only. Used for background work on rows the caller
 * has already proved access to with the user's own client (see /api/trips/[tripId]/videos), and
 * for the signed-out sign-in check, which reads only whether an email is invited or a member
 * (see login/actions.ts) and never returns rows to the caller.
 */
export function createAdminClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !key) throw new Error("Supabase service role is not configured");
  return createClient(url, key, { auth: { persistSession: false, autoRefreshToken: false } });
}
