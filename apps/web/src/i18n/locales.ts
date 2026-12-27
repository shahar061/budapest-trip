/**
 * The app's languages; "pt" is Brazilian Portuguese. The URL never carries the language: src/proxy.ts picks it from the `lang`
 * cookie (the user's setting) or the browser, and rewrites the request to /<locale>/… internally.
 */
export const LOCALES = ["he", "en", "de", "es", "pt", "it"] as const;
export type Locale = (typeof LOCALES)[number];
export const DEFAULT_LOCALE: Locale = "he";

/** Each language is named in itself, so anyone can find theirs. */
export const LANGUAGE_NAMES: Record<Locale, string> = {
  he: "עברית",
  en: "English",
  de: "Deutsch",
  es: "Español",
  pt: "Português (Brasil)",
  it: "Italiano",
};

/** A user's choice: one of the app's languages, or "auto" to follow the browser or phone. */
export type LocalePref = Locale | "auto";

/** Holds the user's LocalePref. Refreshed from user_settings when it expires, so a change made on the phone reaches the web. */
export const LANG_COOKIE = "lang";
export const LANG_COOKIE_MAX_AGE = 60 * 60 * 12;

export const isLocale = (value: unknown): value is Locale => LOCALES.includes(value as Locale);
export const isLocalePref = (value: unknown): value is LocalePref => value === "auto" || isLocale(value);

export const dirOf = (locale: Locale): "rtl" | "ltr" => (locale === "he" ? "rtl" : "ltr");

/** The first of the app's languages in an Accept-Language header ("iw" is old Hebrew), else Hebrew. */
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
    if (isLocale(lang)) return lang;
  }
  return DEFAULT_LOCALE;
}

export function resolveLocale(pref: LocalePref | undefined, acceptLanguage: string | null | undefined): Locale {
  return pref && pref !== "auto" ? pref : fromAcceptLanguage(acceptLanguage);
}
