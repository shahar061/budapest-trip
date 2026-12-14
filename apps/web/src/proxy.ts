import { createServerClient } from "@supabase/ssr";
import type { EmailOtpType } from "@supabase/supabase-js";
import { NextResponse, type NextRequest } from "next/server";
import { createAdminClient } from "@/lib/supabase/admin";

const PUBLIC_PATHS = ["/login", "/auth"];
/** Trip screens from before /t/[tripId]. Installed apps and bookmarks still open them. */
const LEGACY_PATHS = /^\/(?:pool(?:\/import)?|map|timeline|expenses|documents|videos|print)\/?$/;

/** Pages that make sign-in links or change the password: closed while sign-in is off. */
const ACCOUNT_PATHS = ["/access", "/login"];

/**
 * Sign-in switch. With NO_LOGIN_EMAIL set, nobody signs in: a visitor without a session is signed
 * in as that (existing) user on the spot, with a one-time token made by the service role and used
 * right away, so no email is sent. RLS stays as it is, so every visitor sees that user's trips.
 * Unset it to bring sign-in back.
 */
const NO_LOGIN_EMAIL = process.env.NO_LOGIN_EMAIL?.trim().toLowerCase() || null;

/**
 * Refreshes the Supabase session cookie on every request and sends signed-out visitors to /login.
 * For signed-in users, "/" and the old trip paths go straight to a trip: an old path to the same
 * screen of the latest trip (query kept, for the share sheet), "/" to the only trip, and either
 * one to /setup when there is no trip yet. "/" with several trips renders the trip list.
 */
export async function proxy(request: NextRequest) {
  let response = NextResponse.next({ request });

  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll: () => request.cookies.getAll(),
        setAll: (toSet) => {
          toSet.forEach(({ name, value }) => request.cookies.set(name, value));
          response = NextResponse.next({ request });
          toSet.forEach(({ name, value, options }) => response.cookies.set(name, value, options));
        },
      },
    },
  );

  const { data } = await supabase.auth.getClaims();
  const path = request.nextUrl.pathname;
  const isPublic = PUBLIC_PATHS.some((p) => path === p || path.startsWith(`${p}/`));

  if (NO_LOGIN_EMAIL) {
    if (ACCOUNT_PATHS.some((p) => path === p || path.startsWith(`${p}/`))) {
      const url = request.nextUrl.clone();
      url.pathname = "/";
      url.search = "";
      return NextResponse.redirect(url);
    }
    if (!data?.claims) {
      const signedIn = await signInAs(supabase, NO_LOGIN_EMAIL);
      // Redirect to the same URL so the page renders with the new session cookie.
      const redirect = NextResponse.redirect(request.nextUrl.clone());
      response.cookies.getAll().forEach((c) => redirect.cookies.set(c));
      if (signedIn) return redirect;
      return new NextResponse("Sign-in is off, but signing in as NO_LOGIN_EMAIL failed. See the server log.", { status: 500 });
    }
  }

  if (!data?.claims && !isPublic) {
    const url = request.nextUrl.clone();
    url.pathname = "/login";
    url.search = "";
    return NextResponse.redirect(url);
  }

  const legacy = LEGACY_PATHS.test(path);
  if (data?.claims && (path === "/" || legacy)) {
    // RLS limits this to the user's own trips.
    const { data: trips, error } = await supabase
      .from("trips")
      .select("id")
      .order("start_date", { ascending: false })
      .limit(2);
    if (error) console.error("list trips failed", { error: error.message });
    let target: string | null = null;
    if (trips?.length === 0) target = "/setup";
    else if (trips && legacy) target = `/t/${trips[0].id}${path.replace(/\/$/, "")}`;
    else if (trips?.length === 1) target = `/t/${trips[0].id}`;
    if (target) {
      const url = request.nextUrl.clone();
      url.pathname = target;
      if (!legacy) url.search = "";
      const redirect = NextResponse.redirect(url);
      response.cookies.getAll().forEach((c) => redirect.cookies.set(c));
      return redirect;
    }
  }
  return response;
}

/** Signs `supabase` (whose cookies go on the response) in as `email`, without sending an email. */
async function signInAs(supabase: ReturnType<typeof createServerClient>, email: string): Promise<boolean> {
  try {
    const admin = createAdminClient();
    const { data, error } = await admin.auth.admin.generateLink({ type: "magiclink", email });
    if (error) throw error;
    const verified = await supabase.auth.verifyOtp({
      token_hash: data.properties.hashed_token,
      type: data.properties.verification_type as EmailOtpType,
    });
    if (verified.error) throw verified.error;
    return true;
  } catch (error) {
    console.error("no-login sign-in failed", { error: error instanceof Error ? error.message : error });
    return false;
  }
}

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico|manifest.webmanifest|sw.js|offline-docs|icon|apple-icon|.*\\.(?:svg|png|jpg|webp)$).*)"],
};
