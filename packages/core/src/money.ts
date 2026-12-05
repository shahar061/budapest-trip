import type { Currency } from "./schemas";

const SYMBOL: Record<Currency, string> = { HUF: "Ft", EUR: "€", ILS: "₪" };

/** Converts using a rate stored with the expense: 1 unit of `from` = `rate` units of home currency. */
export function toHome(amount: number, rateToHome: number): number {
  return Math.round(amount * rateToHome * 100) / 100;
}

export function formatMoney(amount: number, currency: Currency): string {
  const digits = currency === "HUF" ? 0 : 2;
  const n = new Intl.NumberFormat("he-IL", {
    minimumFractionDigits: 0,
    maximumFractionDigits: digits,
  }).format(amount);
  return currency === "HUF" ? `${n} ${SYMBOL.HUF}` : `${SYMBOL[currency]}${n}`;
}

type SplitRow = { amount: number; rate_to_home: number; paid_by: string; is_shared: boolean };

/**
 * Who owes whom between two people, in home currency. Shared expenses are split 50/50; personal
 * ones count only for their payer. Returns null when the two are even (under half a unit).
 */
export function settle(
  rows: SplitRow[],
  a: string,
  b: string,
): { from: string; to: string; amount: number } | null {
  // Positive: b owes a.
  let net = 0;
  for (const r of rows) {
    if (!r.is_shared) continue;
    const half = toHome(r.amount, r.rate_to_home) / 2;
    if (r.paid_by === a) net += half;
    else if (r.paid_by === b) net -= half;
  }
  net = Math.round(net * 100) / 100;
  if (Math.abs(net) < 0.5) return null;
  return net > 0 ? { from: b, to: a, amount: net } : { from: a, to: b, amount: -net };
}
