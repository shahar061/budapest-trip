import type { Currency } from "./schemas";

/** Converts using a rate stored with the expense: 1 unit of `from` = `rate` units of home currency. */
export function toHome(amount: number, rateToHome: number): number {
  return Math.round(amount * rateToHome * 100) / 100;
}

const formatters = new Map<string, Intl.NumberFormat>();

function formatter(currency: Currency, locale: string): Intl.NumberFormat {
  const key = `${locale} ${currency}`;
  let f = formatters.get(key);
  if (!f) {
    // The currency's own minor units (0 for HUF/JPY, 2 for most), without trailing zeros.
    f = new Intl.NumberFormat(locale, {
      style: "currency",
      currency,
      currencyDisplay: "narrowSymbol",
      minimumFractionDigits: 0,
    });
    formatters.set(key, f);
  }
  return f;
}

export function formatMoney(amount: number, currency: Currency, locale = "he-IL"): string {
  return formatter(currency, locale).format(amount);
}

/** The short sign of a currency: "Ft", "€", "₪", "¥". */
export function currencySymbol(currency: Currency, locale = "he-IL"): string {
  return formatter(currency, locale).formatToParts(0).find((p) => p.type === "currency")?.value ?? currency;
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
