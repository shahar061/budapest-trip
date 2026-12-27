import type he from "../../messages/he.json";
import type en from "../../messages/en.json";
import type de from "../../messages/de.json";
import type es from "../../messages/es.json";
import type pt from "../../messages/pt.json";
import type it from "../../messages/it.json";

// Fails the type check when a key is in one language's file and missing from the other.
type Same<A, B> = [A] extends [B] ? ([B] extends [A] ? true : false) : false;
type Keys<T> = { [K in keyof T]: T[K] extends string ? string : Keys<T[K]> };
type MatchesHebrew<T> = Same<Keys<typeof he>, Keys<T>>;
export const messagesMatch: {
  en: MatchesHebrew<typeof en>;
  de: MatchesHebrew<typeof de>;
  es: MatchesHebrew<typeof es>;
  pt: MatchesHebrew<typeof pt>;
  it: MatchesHebrew<typeof it>;
} = { en: true, de: true, es: true, pt: true, it: true };
