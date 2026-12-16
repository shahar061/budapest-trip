"use server";

import { headers } from "next/headers";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

/**
 * Starts Google sign-in: asks Supabase for Google's consent URL and sends the browser there.
 * Google comes back to /auth/callback, which checks that the email may use the app.
 */
export async function signInWithGoogle(): Promise<void> {
  const h = await headers();
  const origin = h.get("origin") ?? `https://${h.get("host")}`;
  const supabase = await createClient();
  const { data, error } = await supabase.auth.signInWithOAuth({
    provider: "google",
    // select_account lets someone sharing a device pick their own Google account.
    options: { redirectTo: `${origin}/auth/callback`, queryParams: { prompt: "select_account" } },
  });
  if (error || !data.url) {
    console.error("google sign-in failed to start", { error: error?.message });
    redirect("/login?error=google");
  }
  redirect(data.url);
}

/** Signs out and goes back to the sign-in page. */
export async function signOut(): Promise<void> {
  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect("/login");
}
