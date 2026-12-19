import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";

const PUBLIC_PATHS = ["/login", "/auth"];
/** Trip screens from before /t/[tripId]. Installed apps and bookmarks still open them. */
const LEGACY_PATHS = /^\/(?:pool(?:\/import)?|map|timeline|expenses|documents|videos|print)\/?$/;

/**
 * Refreshes the Supabase session cookie on every request and sends signed-out visitors to /login.
 * For signed-in users, "/" and the old trip paths go straight to a trip: an old path to the same
 * screen of the latest trip (query kept, for the share sheet), "/" to the only trip, and either
 * one to /setup when there is no trip yet. "/" with several trips renders the trip list.
 * API calls with a bearer token (the mobile app) pass straight through.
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

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico|manifest.webmanifest|sw.js|offline-docs|icon|apple-icon|.*\\.(?:svg|png|jpg|webp)$).*)"],
};
