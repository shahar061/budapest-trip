import { MAX_TRIP_STOPS, RATE_CURRENCIES, tripDestinationSchema, tripStopSchema, type TripDestination, type TripStop } from "@trip/core";

export type TripFormState = { message?: string };

export type TripFields = { name: string; start: string; end: string; partners: string[]; destination: TripDestination };

/** The most companions one form can invite at once. */
export const MAX_PARTNERS = 20;

const EMAIL_RE = /^[^\s@,;]+@[^\s@,;]+\.[^\s@,;]{2,}$/;

/** Loose check for "looks like an email": the invite only matters once that person signs in with it. */
export function isEmail(s: string): boolean {
  return EMAIL_RE.test(s);
}

/** "לונדון", "לונדון ומנצ׳סטר", "לונדון, מנצ׳סטר וליברפול". */
export function joinNames(names: string[]): string {
  if (names.length <= 1) return names[0] ?? "";
  return `${names.slice(0, -1).join(", ")} ו${names[names.length - 1]}`;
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
export function parseTripForm(formData: FormData): TripFields | string {
  const name = String(formData.get("name") ?? "").trim();
  const start = String(formData.get("start") ?? "");
  const end = String(formData.get("end") ?? "");
  const partners = [
    ...new Set(formData.getAll("partner").map((p) => String(p).trim().toLowerCase()).filter(Boolean)),
  ];

  if (!name || !start || !end) return "צריך שם ותאריכים.";
  if (end < start) return "תאריך החזרה לפני תאריך היציאה.";
  const bad = partners.find((p) => !isEmail(p));
  if (bad) return `״${bad}״ לא נראה כמו מייל.`;
  if (partners.length > MAX_PARTNERS) return `אפשר להזמין עד ${MAX_PARTNERS} אנשים בבת אחת.`;

  let raw: unknown = null;
  try {
    raw = JSON.parse(String(formData.get("stops") ?? "null"));
  } catch {
    raw = null;
  }
  const stops = tripStopSchema.array().min(1).max(MAX_TRIP_STOPS).safeParse(raw);
  if (!stops.success) return "בחרו יעד מהרשימה.";
  const [first] = stops.data;
  const parsed = tripDestinationSchema.safeParse({
    destination: joinNames(stops.data.map((s) => s.destination)),
    countryCode: first.countryCode,
    lat: first.lat,
    lng: first.lng,
    bbox: unionBox(stops.data),
    stops: stops.data,
    timezone: String(formData.get("timezone") ?? ""),
    localCurrency: String(formData.get("localCurrency") ?? "").trim().toUpperCase(),
    homeCurrency: String(formData.get("homeCurrency") ?? "").trim().toUpperCase(),
  });
  if (!parsed.success) return "בדקו את אזור הזמן והמטבעות (קוד בן 3 אותיות, למשל EUR).";
  const d = parsed.data;
  if (!isTimeZone(d.timezone)) return "אזור הזמן לא מוכר.";
  if (!RATE_CURRENCIES.includes(d.homeCurrency)) {
    return `אין שערי המרה ל-${d.homeCurrency}. בחרו מטבע בית אחר (למשל ILS, EUR, USD).`;
  }
  return { name, start, end, partners, destination: d };
}

/** Whole days from `a` to `b` (both YYYY-MM-DD). */
export function daysBetween(a: string, b: string): number {
  return Math.round((Date.parse(`${b}T00:00:00Z`) - Date.parse(`${a}T00:00:00Z`)) / 86_400_000);
}
