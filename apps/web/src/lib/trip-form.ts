import { RATE_CURRENCIES, tripDestinationSchema, type TripDestination } from "@trip/core";

export type TripFormState = { message?: string };

export type TripFields = { name: string; start: string; end: string; partner: string; destination: TripDestination };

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
  const partner = String(formData.get("partner") ?? "").trim().toLowerCase();

  if (!name || !start || !end) return "צריך שם ותאריכים.";
  if (end < start) return "תאריך החזרה לפני תאריך היציאה.";

  let picked: unknown = null;
  try {
    picked = JSON.parse(String(formData.get("place") ?? "null"));
  } catch {
    picked = null;
  }
  const parsed = tripDestinationSchema.safeParse({
    ...(picked && typeof picked === "object" ? picked : {}),
    timezone: String(formData.get("timezone") ?? ""),
    localCurrency: String(formData.get("localCurrency") ?? "").trim().toUpperCase(),
    homeCurrency: String(formData.get("homeCurrency") ?? "").trim().toUpperCase(),
  });
  if (!picked || !parsed.success) {
    return picked ? "בדקו את אזור הזמן והמטבעות (קוד בן 3 אותיות, למשל EUR)." : "בחרו יעד מהרשימה.";
  }
  const d = parsed.data;
  if (!isTimeZone(d.timezone)) return "אזור הזמן לא מוכר.";
  if (!RATE_CURRENCIES.includes(d.homeCurrency)) {
    return `אין שערי המרה ל-${d.homeCurrency}. בחרו מטבע בית אחר (למשל ILS, EUR, USD).`;
  }
  return { name, start, end, partner, destination: d };
}

/** Whole days from `a` to `b` (both YYYY-MM-DD). */
export function daysBetween(a: string, b: string): number {
  return Math.round((Date.parse(`${b}T00:00:00Z`) - Date.parse(`${a}T00:00:00Z`)) / 86_400_000);
}
