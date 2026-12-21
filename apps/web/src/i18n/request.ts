import { cookies, headers } from "next/headers";
import { locale as rootLocale } from "next/root-params";
import { getRequestConfig } from "next-intl/server";
import { DEFAULT_LOCALE, isLocale, isLocalePref, LANG_COOKIE, resolveLocale, type Locale } from "./locales";

/**
 * Pages read the language from the [locale] segment that src/proxy.ts rewrites to. Server Actions
 * and Route Handlers have no root params, so they fall back to the cookie and the browser.
 */
async function currentLocale(): Promise<Locale> {
  try {
    const value = await rootLocale();
    if (isLocale(value)) return value;
  } catch {
    // Not inside the [locale] tree.
  }
  try {
    const pref = (await cookies()).get(LANG_COOKIE)?.value;
    return resolveLocale(isLocalePref(pref) ? pref : undefined, (await headers()).get("accept-language"));
  } catch {
    return DEFAULT_LOCALE;
  }
}

export default getRequestConfig(async () => {
  const locale = await currentLocale();
  return {
    locale,
    messages: (await import(`../../messages/${locale}.json`)).default,
    timeZone: "Asia/Jerusalem",
  };
});
