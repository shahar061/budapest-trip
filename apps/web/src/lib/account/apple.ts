import { createPrivateKey, sign } from "node:crypto";

/** The app's bundle ID: native Sign in with Apple issues its codes and tokens for it. */
const CLIENT_ID = "com.shahar061.trips";
const APPLE = "https://appleid.apple.com";
const TIMEOUT_MS = 15_000;

/** The signed token Apple asks for instead of a client secret. Null when the key isn't set up. */
function clientSecret(): string | null {
  const { APPLE_TEAM_ID: team, APPLE_SIGN_IN_KEY_ID: kid, APPLE_SIGN_IN_PRIVATE_KEY: pem } = process.env;
  if (!team || !kid || !pem) return null;
  const now = Math.floor(Date.now() / 1000);
  const encode = (part: object) => Buffer.from(JSON.stringify(part)).toString("base64url");
  const body = `${encode({ alg: "ES256", kid })}.${encode({ iss: team, iat: now, exp: now + 300, aud: APPLE, sub: CLIENT_ID })}`;
  // An environment variable may hold the key's line breaks as "\n".
  const key = createPrivateKey(pem.replace(/\\n/g, "\n"));
  return `${body}.${sign("sha256", Buffer.from(body), { key, dsaEncoding: "ieee-p1363" }).toString("base64url")}`;
}

async function post(path: string, fields: Record<string, string>): Promise<Response> {
  const res = await fetch(`${APPLE}${path}`, {
    method: "POST",
    body: new URLSearchParams(fields),
    signal: AbortSignal.timeout(TIMEOUT_MS),
  });
  if (!res.ok) throw new Error(`apple ${path}: HTTP ${res.status} ${(await res.text().catch(() => "")).slice(0, 200)}`);
  return res;
}

/**
 * Ends the app's Sign in with Apple access, as Apple requires when an account is deleted. `code` is
 * the authorization code of a sign-in made just now. False when it could not be done: the account
 * is deleted anyway, and the person can remove the app in their Apple Account settings.
 */
export async function revokeApple(code: string): Promise<boolean> {
  try {
    const secret = clientSecret();
    if (!secret) {
      console.warn("apple revoke skipped: APPLE_TEAM_ID, APPLE_SIGN_IN_KEY_ID or APPLE_SIGN_IN_PRIVATE_KEY is not set");
      return false;
    }
    const client = { client_id: CLIENT_ID, client_secret: secret };
    const tokens = (await (await post("/auth/token", { ...client, grant_type: "authorization_code", code })).json()) as {
      refresh_token?: string;
    };
    if (!tokens.refresh_token) throw new Error("apple /auth/token: no refresh token");
    await post("/auth/revoke", { ...client, token: tokens.refresh_token, token_type_hint: "refresh_token" });
    return true;
  } catch (e) {
    console.error("apple revoke failed", { error: (e as Error).message });
    return false;
  }
}
