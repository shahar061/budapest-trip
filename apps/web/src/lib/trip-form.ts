import type { Locale, useTranslations } from "next-intl";
import { MAX_TRIP_STOPS, RATE_CURRENCIES, tripDestinationSchema, tripStopSchema, type TripDestination, type TripStop } from "@trip/core";

type SetupTexts = ReturnType<typeof useTranslations<"setup">>;

export type TripFormState = { message?: string };

export type TripFields = { name: string; start: string; end: string; partners: string[]; destination: TripDestination };

/** The most companions one form can invite at once. */
export const MAX_PARTNERS = 20;

const EMAIL_RE = /^[^\s@,;]+@[^\s@,;]+\.[^\s@,;]{2,}$/;

/** Loose check for "looks like an email": the invite only matters once that person signs in with it. */
export function isEmail(s: string): boolean {
  return EMAIL_RE.test(s);
}

/** "London, Manchester and Liverpool", in the page's language. */
export function joinNames(names: string[], locale: Locale): string {
  return new Intl.ListFormat(locale === "en" ? "en-GB" : locale, { type: "conjunction" }).format(names);
}

/** The box around every stop's box (west, south, east, north), or null when no stop has one. */
export function unionBox(stops: Pick<TripStop, "bbox">[]): [number, number, number, number] | null {
  const boxes = stops.map((s) => s.bbox).filter((b): b is [number, number, number, number] => !!b);
  if (!boxes.length) return null;
  return [
    Math.min(...boxes.map((b) => b[0])),
    Math.min(...boxes.map((b) => b[1])),
    Math.max(...boxes.map((b) => b[2])),
    Math.max(...boxes.map((b) => b[3])),
  ];
}

/** A country code ("GB") as its flag emoji. */
export function flagEmoji(countryCode: string): string {
  if (!/^[A-Za-z]{2}$/.test(countryCode)) return "";
  return String.fromCodePoint(...[...countryCode.toUpperCase()].map((c) => 0x1f1e6 + c.charCodeAt(0) - 65));
}

function isTimeZone(tz: string): boolean {
  try {
    new Intl.DateTimeFormat("en", { timeZone: tz });
    return true;
  } catch {
    return false;
  }
}

/** Reads and checks the trip form that /setup and the trip's edit page share. A string is the error to show. */
export function parseTripForm(formData: FormData, t: SetupTexts, locale: Locale): TripFields | string {
  const name = String(formData.get("name") ?? "").trim();
  const start = String(formData.get("start") ?? "");
  const end = String(formData.get("end") ?? "");
  const partners = [
    ...new Set(formData.getAll("partner").map((p) => String(p).trim().toLowerCase()).filter(Boolean)),
  ];

  if (!name || !start || !end) return t("needNameDates");
  if (end < start) return t("endBeforeStart");
  const bad = partners.find((p) => !isEmail(p));
  if (bad) return t("badEmail", { email: bad });
  if (partners.length > MAX_PARTNERS) return t("tooMany", { max: MAX_PARTNERS });

  let raw: unknown = null;
  try {
    raw = JSON.parse(String(formData.get("stops") ?? "null"));
  } catch {
    raw = null;
  }
  const stops = tripStopSchema.array().min(1).max(MAX_TRIP_STOPS).safeParse(raw);
  if (!stops.success) return t("pickDestination");
  const [first] = stops.data;
  const parsed = tripDestinationSchema.safeParse({
    destination: joinNames(stops.data.map((s) => s.destination), locale),
    countryCode: first.countryCode,
    lat: first.lat,
    lng: first.lng,
    bbox: unionBox(stops.data),
    stops: stops.data,
    timezone: String(formData.get("timezone") ?? ""),
    localCurrency: String(formData.get("localCurrency") ?? "").trim().toUpperCase(),
    homeCurrency: String(formData.get("homeCurrency") ?? "").trim().toUpperCase(),
  });
  if (!parsed.success) return t("checkSettings");
  const d = parsed.data;
  if (!isTimeZone(d.timezone)) return t("badTimezone");
  if (!RATE_CURRENCIES.includes(d.homeCurrency)) {
    return t("noHomeRates", { currency: d.homeCurrency });
  }
  return { name, start, end, partners, destination: d };
}

/** Whole days from `a` to `b` (both YYYY-MM-DD). */
export function daysBetween(a: string, b: string): number {
  return Math.round((Date.parse(`${b}T00:00:00Z`) - Date.parse(`${a}T00:00:00Z`)) / 86_400_000);
}
