import type { Locale } from "./locales";
import type messages from "../../messages/he.json";

// Typed keys for useTranslations / getTranslations. Hebrew is the source; see messages-check.ts.
declare module "next-intl" {
  interface AppConfig {
    Locale: Locale;
    Messages: typeof messages;
  }
}
