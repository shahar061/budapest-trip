import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";
import { isAppLocale, isLocalePref, LANG_COOKIE, LANG_COOKIE_MAX_AGE, resolveLocale, type LocalePref } from "@/i18n/locales";

/** Pages of text that anyone can read. The app and the stores link to them with ?lang=he, ?lang=en or another of the app's languages. */
const INFO_PATHS = ["/privacy", "/terms", "/delete-account", "/support", "/welcome"];
const PUBLIC_PATHS = ["/login", "/auth", ...INFO_PATHS];
/** Trip screens from before /t/[tripId]. Installed apps and bookmarks still open them. */
const LEGACY_PATHS = /^\/(?:pool(?:\/import)?|map|timeline|expenses|documents|videos|print)\/?$/;
/** Route Handlers live outside app/[locale] and are never rewritten. */
const UNLOCALIZED = /^\/(?:api|auth)(?:\/|$)/;

/**
 * Refreshes the Supabase session cookie on every request and sends signed-out visitors to /login,
 * except on "/", where they get the public home page (/welcome) under the same address.
 * For signed-in users, "/" and the old trip paths go straight to a trip: an old path to the same
 * screen of the latest trip (query kept, for the share sheet), "/" to the only trip, and either
 * one to /setup when there is no trip yet. "/" with several trips, or with an invitation to answer,
 * renders the trip list.
 * API calls with a bearer token (the mobile app) pass straight through.
 *
 * Pages are then rewritten to /<locale>/<path> (app/[locale]), keeping the URL as it is. The
 * language is the user's setting from the `lang` cookie; when that is missing or expired it is
 * read again from user_settings, and "auto" (or signed out) follows the browser.
 */
export async function proxy(request: NextRequest) {
  // The mobile app calls the API with its access token instead of a cookie; the route checks it.
  if (request.nextUrl.pathname.startsWith("/api/") && /^Bearer\s/i.test(request.headers.get("authorization") ?? "")) {
    return NextResponse.next({ request });
  }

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

  let pref = request.cookies.get(LANG_COOKIE)?.value as LocalePref | undefined;
  let refreshed = false;
  if (!isLocalePref(pref)) {
    pref = undefined;
    if (data?.claims && !UNLOCALIZED.test(path)) {
      // RLS limits this to the user's own row; no row yet means the device's language.
      const { data: row, error } = await supabase.from("user_settings").select("locale").maybeSingle();
      if (error) console.error("read user settings failed", { error: error.message });
      else {
        pref = (row?.locale as LocalePref | null) ?? "auto";
        refreshed = true;
      }
    }
  }
  /** Carries the refreshed Supabase session, and the language setting when it was just read. */
  const withCookies = (res: NextResponse) => {
    response.cookies.getAll().forEach((c) => res.cookies.set(c));
    if (refreshed && pref) res.cookies.set(LANG_COOKIE, pref, { path: "/", maxAge: LANG_COOKIE_MAX_AGE, sameSite: "lax" });
    return res;
  };

  const isHome = !data?.claims && path === "/";
  if (!data?.claims && !isPublic && !isHome) {
    const url = request.nextUrl.clone();
    url.pathname = "/login";
    url.search = "";
    return withCookies(NextResponse.redirect(url));
  }

  const legacy = LEGACY_PATHS.test(path);
  if (data?.claims && (path === "/" || legacy)) {
    // RLS limits this to the user's own trips.
    const [{ data: trips, error }, invited] = await Promise.all([
      supabase.from("trips").select("id").order("start_date", { ascending: false }).limit(2),
      legacy ? null : supabase.rpc("my_invites"),
    ]);
    if (error) console.error("list trips failed", { error: error.message });
    if (invited?.error) console.error("my_invites failed", { error: invited.error.message });
    let target: string | null = null;
    if (invited?.data?.length) target = null;
    else if (trips?.length === 0) target = "/setup";
    else if (trips && legacy) target = `/t/${trips[0].id}${path.replace(/\/$/, "")}`;
    else if (trips?.length === 1) target = `/t/${trips[0].id}`;
    if (target) {
      const url = request.nextUrl.clone();
      url.pathname = target;
      if (!legacy) url.search = "";
      return withCookies(NextResponse.redirect(url));
    }
  }
  if (UNLOCALIZED.test(path)) return withCookies(response);

  const page = isHome ? "/welcome" : path;
  const asked = INFO_PATHS.includes(page) ? request.nextUrl.searchParams.get("lang") : null;
  const url = request.nextUrl.clone();
  url.pathname = `/${resolveLocale(isAppLocale(asked) ? asked : pref, request.headers.get("accept-language"))}${page === "/" ? "" : page}`;
  return withCookies(NextResponse.rewrite(url, { request }));
}

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico|manifest.webmanifest|sw.js|offline-docs|icon|apple-icon|.*\\.(?:svg|png|jpg|webp)$).*)"],
};
