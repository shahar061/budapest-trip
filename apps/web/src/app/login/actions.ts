"use server";

import { headers } from "next/headers";
import { redirect } from "next/navigation";
import { maySignIn } from "@/lib/access";
import { createClient } from "@/lib/supabase/server";

export type LoginState = { status: "idle" | "sent" | "error"; message?: string };

/** Sends a sign-in link to an email in ALLOWED_EMAILS, or to one invited to (or already on) a trip. */
export async function sendMagicLink(_prev: LoginState, formData: FormData): Promise<LoginState> {
  const email = String(formData.get("email") ?? "").trim().toLowerCase();
  if (!email.includes("@")) return { status: "error", message: "כתובת המייל לא תקינה." };

  // Same answer whether or not the email is allowed, so the form doesn't reveal who has access.
  if (!(await maySignIn(email))) return { status: "sent" };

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

/** Signs in with email and password, for when sign-in emails can't be sent. Set the password at /access. */
export async function signInWithPassword(_prev: LoginState, formData: FormData): Promise<LoginState> {
  const email = String(formData.get("email") ?? "").trim().toLowerCase();
  const password = String(formData.get("password") ?? "");
  if (!email.includes("@") || !password) return { status: "error", message: "צריך מייל וסיסמה." };

  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) return { status: "error", message: "המייל או הסיסמה לא נכונים." };
  redirect("/");
}
