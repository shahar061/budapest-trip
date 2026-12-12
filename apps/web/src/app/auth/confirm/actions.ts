"use server";

import type { EmailOtpType } from "@supabase/supabase-js";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

/** Verifies the one-time token from a link made at /access and sets the session cookie. */
export async function confirmSignIn(formData: FormData) {
  const tokenHash = String(formData.get("token_hash") ?? "");
  const type = String(formData.get("type") || "magiclink") as EmailOtpType;
  if (!tokenHash) redirect("/login?error=link");

  const supabase = await createClient();
  const { error } = await supabase.auth.verifyOtp({ token_hash: tokenHash, type });
  if (error) {
    console.error("auth confirm failed", { type, error: error.message });
    redirect(`/login?error=link&reason=${encodeURIComponent(error.message)}`);
  }
  redirect("/access?welcome=1");
}
