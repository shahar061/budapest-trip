"use server";

import { headers } from "next/headers";
import { maySignIn } from "@/lib/access";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";

export type AccessState = { status: "idle" | "done" | "error"; message?: string; link?: string };

/**
 * Makes a one-time sign-in link for a companion without sending any email, for the signed-in user
 * to pass on by hand (WhatsApp, SMS). Only for emails that may sign in anyway (ALLOWED_EMAILS, or
 * invited to or on a trip), and only for a signed-in caller.
 */
export async function createSignInLink(_prev: AccessState, formData: FormData): Promise<AccessState> {
  const supabase = await createClient();
  const { data: auth } = await supabase.auth.getUser();
  if (!auth.user) return { status: "error", message: "צריך להיות מחוברים." };

  const email = String(formData.get("email") ?? "").trim().toLowerCase();
  if (!email.includes("@")) return { status: "error", message: "כתובת המייל לא תקינה." };
  if (!(await maySignIn(email))) {
    return { status: "error", message: "המייל הזה לא מוזמן לאף טיול. הזמינו אותו קודם בעריכת הטיול." };
  }

  try {
    const admin = createAdminClient();
    const { data, error } = await admin.auth.admin.generateLink({ type: "magiclink", email });
    if (error) throw error;
    const h = await headers();
    const origin = h.get("origin") ?? `https://${h.get("host")}`;
    // A first-time email gets a signup link, so the type comes from Supabase.
    const link = `${origin}/auth/confirm?token_hash=${encodeURIComponent(data.properties.hashed_token)}&type=${data.properties.verification_type}`;
    return { status: "done", link };
  } catch (error) {
    console.error("sign-in link failed", { error: error instanceof Error ? error.message : error });
    return { status: "error", message: "לא הצלחנו ליצור קישור. נסו שוב." };
  }
}

/** Sets a password for the signed-in user, so later sign-ins don't need an email. */
export async function setPassword(_prev: AccessState, formData: FormData): Promise<AccessState> {
  const password = String(formData.get("password") ?? "");
  if (password.length < 8) return { status: "error", message: "סיסמה של 8 תווים לפחות." };

  const supabase = await createClient();
  const { error } = await supabase.auth.updateUser({ password });
  if (error) {
    console.error("set password failed", { error: error.message });
    return { status: "error", message: "לא הצלחנו לשמור את הסיסמה. נסו שוב." };
  }
  return { status: "done", message: "הסיסמה נשמרה. מעכשיו אפשר להיכנס עם מייל וסיסמה." };
}
