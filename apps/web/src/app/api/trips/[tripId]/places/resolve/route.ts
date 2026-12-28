import { getTranslations } from "next-intl/server";
import { isShortMapsLink, parseMapsLink } from "@trip/core";
import { findTrip } from "@/lib/trip";

const err = (status: number, message: string) => Response.json({ error: message }, { status });

/**
 * GET ?url=<maps.app.goo.gl link>: follows a Google Maps share link's redirects (only to Google
 * hosts) and returns the point in the full link. The browser can't, since the redirect is cross-origin.
 */
export async function GET(request: Request, ctx: RouteContext<"/api/trips/[tripId]/places/resolve">) {
  const t = await getTranslations("errors");
  const trip = await findTrip((await ctx.params).tripId);
  if (!trip) return err(404, t("tripNotFound"));
  const raw = new URL(request.url).searchParams.get("url") ?? "";
  if (!isShortMapsLink(raw)) return err(400, t("notMapsLink"));

  let url = raw.trim();
  for (let hop = 0; hop < 4; hop++) {
    const point = parseMapsLink(url);
    if (point) return Response.json({ point });
    const host = new URL(url).hostname.toLowerCase();
    const google = host === "goo.gl" || host === "g.co" || host.endsWith(".goo.gl") || /(^|\.)google\.[a-z.]+$/.test(host);
    if (!google) break;
    let res: Response;
    try {
      res = await fetch(url, { redirect: "manual", signal: AbortSignal.timeout(6_000), headers: { "User-Agent": "Mozilla/5.0" } });
    } catch (e) {
      console.error("expand maps link failed", { tripId: trip.id, error: (e as Error).message });
      return err(502, t("linkFailed"));
    }
    const next = res.headers.get("location");
    if (!next) break;
    url = new URL(next, url).href;
  }
  return err(422, t("linkNoPoint"));
}
