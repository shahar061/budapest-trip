import { NextResponse, type NextRequest } from "next/server";
import { LANG_COOKIE } from "@/i18n/locales";
import { maySignIn } from "@/lib/access";
import { createClient } from "@/lib/supabase/server";

/**
 * Where Google sign-in lands: swaps the one-time code for a session cookie, then lets the user in
 * only if their email is in ALLOWED_EMAILS or invited to (or on) a trip. Anyone else is signed out.
 */
export async function GET(request: NextRequest) {
  const { searchParams, origin } = request.nextUrl;
  const code = searchParams.get("code");
  if (!code) {
    // Google sends ?error=access_denied when the user cancels.
    const reason = searchParams.get("error_description") ?? searchParams.get("error");
    return NextResponse.redirect(`${origin}/login?error=google${reason ? `&reason=${encodeURIComponent(reason)}` : ""}`);
  }

  const supabase = await createClient();
  const { data, error } = await supabase.auth.exchangeCodeForSession(code);
  if (error) {
    console.error("auth callback failed", { error: error.message });
    return NextResponse.redirect(`${origin}/login?error=google&reason=${encodeURIComponent(error.message)}`);
  }

  const email = data.user.email?.trim().toLowerCase() ?? "";
  if (!email || !(await maySignIn(email))) {
    console.warn("google sign-in refused", { email });
    await supabase.auth.signOut();
    return NextResponse.redirect(`${origin}/login?error=denied&email=${encodeURIComponent(email)}`);
  }
  // Someone else may have used this browser: read the language from this user's settings.
  const response = NextResponse.redirect(`${origin}/`);
  response.cookies.delete(LANG_COOKIE);
  return response;
}
