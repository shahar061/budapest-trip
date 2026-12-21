import type he from "../../messages/he.json";
import type en from "../../messages/en.json";

// Fails the type check when a key is in one language's file and missing from the other.
type Same<A, B> = [A] extends [B] ? ([B] extends [A] ? true : false) : false;
type Keys<T> = { [K in keyof T]: T[K] extends string ? string : Keys<T[K]> };
export const messagesMatch: Same<Keys<typeof he>, Keys<typeof en>> = true;
