import { useLocale, useTranslations, type Locale } from "next-intl";
import { currencySymbol, formatMoney, type Currency, type ItineraryItem, type Place } from "@trip/core";
import { dayLabel } from "@/lib/days";
import type { Leg } from "@/lib/timeline";

type Translate<Namespace extends "format" | "labels"> = ReturnType<typeof useTranslations<Namespace>>;

/** Days, durations, distances and item names in the page's language. */
export function tripFormat(t: Translate<"format">, tl: Translate<"labels">, locale: Locale) {
  const label = (iso: string) => dayLabel(iso, locale);
  const decimal = (n: number) => n.toLocaleString(locale, { minimumFractionDigits: 1, maximumFractionDigits: 1 });
  /** 340 → "340 m", 1250 → "1.3 km". */
  const distance = (m: number) =>
    m < 1000 ? t("meters", { value: Math.round(m / 10) * 10 }) : t("km", { value: decimal(m / 1000) });
  return {
    dayLabel: label,
    /** "Sun 27.12" */
    shortDay: (iso: string) => `${label(iso).weekday} ${label(iso).full}`,
    /** The heading of a day: "Sun", in Hebrew "יום א׳". */
    weekday: (iso: string) => t("weekday", { weekday: label(iso).weekday }),
    /** "Sunday", in Hebrew "יום ראשון". */
    longWeekday: (iso: string) =>
      new Intl.DateTimeFormat(locale, { weekday: "long", timeZone: "UTC" }).format(new Date(`${iso}T00:00:00Z`)),
    /** "Day 2 · Sun 27.12" */
    numberedDay: (iso: string, index: number, date = label(iso).full) =>
      t("numberedDay", { number: index + 1, weekday: label(iso).weekday, date }),
    days: (count: number) => t("days", { count }),
    items: (count: number) => t("items", { count }),
    /** 45 → "45 min", 90 → "1:30 h". */
    duration(min: number): string {
      if (min < 60) return t("minutes", { count: min });
      const m = min % 60;
      return t("hours", { value: `${Math.floor(min / 60)}${m ? `:${String(m).padStart(2, "0")}` : ""}` });
    },
    money: (amount: number, currency: Currency) => formatMoney(amount, currency, locale),
    currencySymbol: (currency: Currency) => currencySymbol(currency, locale),
    distance,
    leg: (leg: Leg) =>
      t(leg.mode === "walk" ? "walkLeg" : "transitLeg", { minutes: leg.minutes, distance: distance(leg.meters) }),
    /** A place item's place name, else its own title. */
    itemTitle: (item: ItineraryItem, place: Place | undefined) => place?.name ?? item.title ?? t("deletedPlace"),
    /** The item's place category, or its kind for flights, notes etc. */
    itemLabel: (item: ItineraryItem, place: Place | undefined) =>
      item.kind === "place" ? tl(`category.${place?.category ?? "other"}`) : tl(`itemKind.${item.kind}`),
  };
}

/** tripFormat for components. Async server components call tripFormat with getTranslations. */
export function useFormat() {
  return tripFormat(useTranslations("format"), useTranslations("labels"), useLocale());
}
