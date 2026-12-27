/**
 * The app's languages. The URL never carries the language: src/proxy.ts picks it from the `lang`
 * cookie (the user's setting) or the browser, and rewrites the request to /<locale>/… internally.
 */
export const LOCALES = ["he", "en"] as const;
export type Locale = (typeof LOCALES)[number];
export const DEFAULT_LOCALE: Locale = "he";

/** Languages of the mobile app that the website isn't translated to. It shows English to whoever uses them. */
export const APP_ONLY_LOCALES = ["de", "es", "pt", "it"] as const;
export type AppLocale = Locale | (typeof APP_ONLY_LOCALES)[number];

/** A user's choice: one of the app's languages, or "auto" to follow the browser or phone. */
export type LocalePref = AppLocale | "auto";

/** Holds the user's LocalePref. Refreshed from user_settings when it expires, so a change made on the phone reaches the web. */
export const LANG_COOKIE = "lang";
export const LANG_COOKIE_MAX_AGE = 60 * 60 * 12;

export const isLocale = (value: unknown): value is Locale => LOCALES.includes(value as Locale);
export const isAppLocale = (value: unknown): value is AppLocale =>
  isLocale(value) || APP_ONLY_LOCALES.includes(value as (typeof APP_ONLY_LOCALES)[number]);
export const isLocalePref = (value: unknown): value is LocalePref => value === "auto" || isAppLocale(value);

/** The website's language for one of the app's languages. */
const onWebsite = (locale: AppLocale): Locale => (isLocale(locale) ? locale : "en");

export const dirOf = (locale: Locale): "rtl" | "ltr" => (locale === "he" ? "rtl" : "ltr");

/** The website's language for the first of the app's languages in an Accept-Language header ("iw" is old Hebrew), else Hebrew. */
export function fromAcceptLanguage(header: string | null | undefined): Locale {
  const tags = (header ?? "")
    .split(",")
    .map((part) => {
      const [tag, ...params] = part.trim().toLowerCase().split(";");
      const q = Number(params.find((p) => p.trim().startsWith("q="))?.trim().slice(2) ?? 1);
      return { lang: tag.split("-")[0], q: Number.isNaN(q) ? 0 : q };
    })
    .filter((t) => t.lang && t.q > 0)
    .sort((a, b) => b.q - a.q);
  for (const { lang } of tags) {
    if (lang === "iw") return "he";
    if (isAppLocale(lang)) return onWebsite(lang);
  }
  return DEFAULT_LOCALE;
}

export function resolveLocale(pref: LocalePref | undefined, acceptLanguage: string | null | undefined): Locale {
  return pref && pref !== "auto" ? onWebsite(pref) : fromAcceptLanguage(acceptLanguage);
}
