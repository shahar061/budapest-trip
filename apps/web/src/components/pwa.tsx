"use client";

import { useTranslations } from "next-intl";
import { useEffect } from "react";
import { OFFLINE_SECTIONS, warmPages } from "@/lib/offline/docs-cache";
import { useOnline } from "@/lib/offline/use-online";
import { tripPath } from "@/lib/trip-path";
import { useTripId } from "@/lib/use-trip-path";

/**
 * Registers the service worker (public/sw.js) and, while online, asks it to refresh its stored copy
 * of the open trip's read-only views so they open with no network. Production only: in dev the cached pages
 * would mask code changes.
 */
export function ServiceWorker() {
  const online = useOnline();
  const tripId = useTripId();

  useEffect(() => {
    if (process.env.NODE_ENV !== "production" || !("serviceWorker" in navigator)) return;
    navigator.serviceWorker.register("/sw.js", { scope: "/" }).catch((err: Error) =>
      console.error("service worker registration failed", { error: err.message }));
  }, []);

  useEffect(() => {
    if (!online || !tripId || !("serviceWorker" in navigator)) return;
    const warm = () => warmPages(OFFLINE_SECTIONS.map((s) => tripPath(tripId, s)));
    if (navigator.serviceWorker.controller) warm();
    navigator.serviceWorker.addEventListener("controllerchange", warm);
    return () => navigator.serviceWorker.removeEventListener("controllerchange", warm);
  }, [online, tripId]);

  return null;
}

/** A small pill at the top while the device has no connection. */
export function OfflineIndicator() {
  const t = useTranslations("app");
  const online = useOnline();
  if (online) return null;
  return (
    <div role="status"
      className="pointer-events-none fixed inset-x-0 top-[calc(env(safe-area-inset-top)+8px)] z-40 flex justify-center">
      <span className="flex items-center gap-1.5 rounded-full bg-ink px-3 py-1 text-xs font-medium text-white shadow-md">
        <svg aria-hidden="true" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor"
          strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
          <path d="M2 8.5a15 15 0 0 1 20 0M5 12a10 10 0 0 1 14 0M8.5 15.5a5 5 0 0 1 7 0M12 19h.01M3 3l18 18" />
        </svg>
        {t("offlineSaved")}
      </span>
    </div>
  );
}
