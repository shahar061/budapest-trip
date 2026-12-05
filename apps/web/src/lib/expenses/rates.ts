import { cacheLife } from "next/cache";
import type { Currency, RatesToHome } from "@trip/core";

const FRANKFURTER = "https://api.frankfurter.dev/v1";

/**
 * Units of `home` per one unit of each of `currencies` for one day, from Frankfurter (ECB rates,
 * free, no key, about 30 major currencies). Asks with `home` as the base and inverts. A currency
 * the ECB doesn't publish is left out of `rates`. Future days have no rate yet, so callers pass at
 * most today; weekends and holidays come back as the last business day. Cached per day on the server.
 */
export async function getRatesToHome(date: string, home: Currency, currencies: Currency[]): Promise<RatesToHome> {
  "use cache";
  cacheLife("days");
  const others = [...new Set(currencies)].filter((c) => c !== home).sort();
  const rates: Record<Currency, number> = { [home]: 1 };
  if (others.length === 0) return { date, rates };
  const res = await fetch(`${FRANKFURTER}/${date}?base=${home}&symbols=${others.join(",")}`);
  if (!res.ok) throw new Error(`frankfurter ${date} ${home}: ${res.status}`);
  const body = (await res.json()) as { date: string; rates: Record<string, number | undefined> };
  for (const c of others) {
    const perHome = body.rates[c];
    if (perHome) rates[c] = 1 / perHome;
  }
  return { date: body.date, rates };
}
