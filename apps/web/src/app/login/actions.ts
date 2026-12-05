"use server";

import { headers } from "next/headers";
import { createClient } from "@/lib/supabase/server";

export type LoginState = { status: "idle" | "sent" | "error"; message?: string };

function allowedEmails(): string[] {
  return (process.env.ALLOWED_EMAILS ?? "")
    .split(",")
    .map((e) => e.trim().toLowerCase())
    .filter(Boolean);
}

/** Sends a sign-in link, but only to the emails listed in ALLOWED_EMAILS. */
export async function sendMagicLink(_prev: LoginState, formData: FormData): Promise<LoginState> {
  const email = String(formData.get("email") ?? "").trim().toLowerCase();
  if (!email.includes("@")) return { status: "error", message: "כתובת המייל לא תקינה." };

  // Same answer whether or not the email is allowed, so the form doesn't reveal who has access.
  if (!allowedEmails().includes(email)) return { status: "sent" };

  const h = await headers();
  const origin = h.get("origin") ?? `https://${h.get("host")}`;
  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithOtp({
    email,
    options: { emailRedirectTo: `${origin}/auth/callback` },
  });
  if (error) {
    console.error("magic link failed", { email, error: error.message });
    return { status: "error", message: "לא הצלחנו לשלוח את הקישור. נסו שוב בעוד דקה." };
  }
  return { status: "sent" };
}
