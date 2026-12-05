import { cacheLife } from "next/cache";
import type { RatesToHome } from "@trip/core";

const FRANKFURTER = "https://api.frankfurter.dev/v1";

/**
 * ILS per HUF / EUR / ILS for one day, from Frankfurter (ECB rates, free, no key). Frankfurter has no
 * HUF→ILS pair, so both go through EUR. Future days have no rate yet, so callers pass at most today;
 * weekends and holidays come back as the last business day. Cached per day on the server.
 */
export async function getRatesToHome(date: string): Promise<RatesToHome> {
  "use cache";
  cacheLife("days");
  const res = await fetch(`${FRANKFURTER}/${date}?base=EUR&symbols=HUF,ILS`);
  if (!res.ok) throw new Error(`frankfurter ${date}: ${res.status}`);
  const body = (await res.json()) as { date: string; rates: { HUF?: number; ILS?: number } };
  const { HUF, ILS } = body.rates;
  if (!HUF || !ILS) throw new Error(`frankfurter ${date}: missing rates`);
  return { date: body.date, rates: { ILS: 1, EUR: ILS, HUF: ILS / HUF } };
}
