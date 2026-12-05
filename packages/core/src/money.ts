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
