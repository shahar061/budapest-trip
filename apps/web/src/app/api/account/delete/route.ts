import { revokeApple } from "@/lib/account/apple";
import { ChoicesOutdatedError, deleteAccount, type TripChoices } from "@/lib/account/delete";
import { createAdminClient } from "@/lib/supabase/admin";
import { createClient } from "@/lib/supabase/server";

export const maxDuration = 300;

const UUID = /^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const err = (status: number, code: string) => Response.json({ code }, { status });

function readChoices(value: unknown): TripChoices | null {
  if (typeof value !== "object" || value === null || Array.isArray(value)) return null;
  const ok = Object.entries(value).every(([trip, heir]) => UUID.test(trip) && (heir === null || (typeof heir === "string" && UUID.test(heir))));
  return ok ? (value as TripChoices) : null;
}

/**
 * POST: deletes the signed-in user's account for good. Body:
 * `{ "trips": { "<trip id>": "<new organizer's id>" | null }, "appleCode"?: string }`, with an entry
 * for each shared trip they organize (null deletes it for everyone). Answers 409
 * `choices_outdated` when those trips changed meanwhile, and nothing is deleted then.
 * `appleRevoked` is false when Apple's side is left for the person to remove.
 */
export async function POST(request: Request) {
  const supabase = await createClient();
  // Asks the auth server, not only the token's signature: this must not run on a signed-out session.
  const token = request.headers.get("authorization")?.match(/^Bearer\s+(\S+)$/i)?.[1];
  const { data, error } = await supabase.auth.getUser(token);
  if (error || !data.user) return err(401, "signed_out");
  const { user } = data;

  const body = (await request.json().catch(() => null)) as { trips?: unknown; appleCode?: unknown } | null;
  const choices = readChoices(body?.trips);
  if (!choices) return err(400, "bad_request");

  try {
    await deleteAccount(createAdminClient(), user.id, choices);
  } catch (e) {
    if (e instanceof ChoicesOutdatedError) return err(409, "choices_outdated");
    console.error("delete account failed", { userId: user.id, error: (e as Error).message });
    return err(500, "failed");
  }
  console.info("account deleted");

  const apple = user.identities?.some((i) => i.provider === "apple") ?? false;
  const code = typeof body?.appleCode === "string" ? body.appleCode : null;
  return Response.json({ appleRevoked: !apple || (code !== null && (await revokeApple(code))) });
}
