import { createServerClient } from "@supabase/ssr";
import { createClient as createTokenClient } from "@supabase/supabase-js";
import { cookies, headers } from "next/headers";

/** The access token of a request from the mobile app, which signs in natively and has no cookies. */
async function bearerToken(): Promise<string | null> {
  const value = (await headers()).get("authorization");
  return value?.match(/^Bearer\s+(\S+)$/i)?.[1] ?? null;
}

/**
 * Supabase client for Server Components, Server Actions and Route Handlers. Acts as the signed-in
 * user: from the session cookie on the web, or from an `Authorization: Bearer <access token>`
 * header from the mobile app. Either way RLS sees the same user.
 */
export async function createClient() {
  const token = await bearerToken();
  if (token) {
    const client = createTokenClient(process.env.NEXT_PUBLIC_SUPABASE_URL!, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!, {
      global: { headers: { Authorization: `Bearer ${token}` } },
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    // There is no stored session, so verify the header's token wherever callers ask for claims.
    const getClaims = client.auth.getClaims.bind(client.auth);
    client.auth.getClaims = (jwt, options) => getClaims(jwt ?? token, options);
    return client;
  }

  const cookieStore = await cookies();
  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll: () => cookieStore.getAll(),
        setAll: (toSet) => {
          try {
            toSet.forEach(({ name, value, options }) => cookieStore.set(name, value, options));
          } catch {
            // Called from a Server Component, where cookies are read-only. The proxy refreshes the session.
          }
        },
      },
    },
  );
}
