import { useSyncExternalStore } from "react";

const DESKTOP_QUERY = "(min-width: 768px)";

/** True at the md breakpoint and up. Null on the server and until hydration. */
export function useIsDesktop(): boolean | null {
  return useSyncExternalStore<boolean | null>(
    (cb) => {
      const mq = window.matchMedia(DESKTOP_QUERY);
      mq.addEventListener("change", cb);
      return () => mq.removeEventListener("change", cb);
    },
    () => window.matchMedia(DESKTOP_QUERY).matches,
    () => null,
  );
}
