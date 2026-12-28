import type { Locale } from "@/i18n/locales";
import type { Trip } from "@/lib/trip";

/** Every date from start to end inclusive, as YYYY-MM-DD. */
export function tripDays(trip: Pick<Trip, "start_date" | "end_date">): string[] {
  const days: string[] = [];
  const d = new Date(`${trip.start_date}T00:00:00Z`);
  const end = new Date(`${trip.end_date}T00:00:00Z`);
  while (d <= end) {
    days.push(d.toISOString().slice(0, 10));
    d.setUTCDate(d.getUTCDate() + 1);
  }
  return days;
}

const HEBREW_WEEKDAY = ["א׳", "ב׳", "ג׳", "ד׳", "ה׳", "ו׳", "ש׳"];

/** "24.12", without a year. */
const shortDate = (iso: string) => `${Number(iso.slice(8, 10))}.${Number(iso.slice(5, 7))}`;

export function dayLabel(iso: string, locale: Locale): { weekday: string; day: string; full: string } {
  const d = new Date(`${iso}T00:00:00Z`);
  const weekday = locale === "he"
    ? HEBREW_WEEKDAY[d.getUTCDay()]
    : new Intl.DateTimeFormat(locale, { weekday: "short", timeZone: "UTC" }).format(d);
  return { weekday, day: String(d.getUTCDate()), full: shortDate(iso) };
}

/** Today's date in the trip's timezone, as YYYY-MM-DD. */
export function tripToday(timeZone: string, now = new Date()): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone }).format(now);
}

/** Minutes since midnight in the trip's timezone. */
export function tripMinutesNow(timeZone: string, now = new Date()): number {
  const [h, m] = new Intl.DateTimeFormat("en-GB", { timeZone, hour: "2-digit", minute: "2-digit", hourCycle: "h23" })
    .format(now).split(":").map(Number);
  return h * 60 + m;
}

/** "March 13 – 17, 2027" in the page's language. */
export function longDateRange(start: string, end: string, locale: Locale): string {
  return new Intl.DateTimeFormat(locale, { day: "numeric", month: "long", year: "numeric", timeZone: "UTC" })
    .formatRange(new Date(`${start}T00:00:00Z`), new Date(`${end}T00:00:00Z`));
}

/** "24.12–30.12.2026", the way trip lists show a trip's dates. */
export function tripDateRange(start: string, end: string): string {
  return `${shortDate(start)}–${shortDate(end)}.${end.slice(0, 4)}`;
}
