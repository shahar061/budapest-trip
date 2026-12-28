/**
 * Documents marked "available offline" are copied into Cache Storage on every device that opens
 * the app, keyed by a same-origin URL the service worker serves (public/sw.js). Opening that URL
 * works with no network, and the PDF/image viewer sees a normal same-origin file.
 */

/** Must match DOCS_CACHE in public/sw.js. */
export const DOCS_CACHE = "trip-docs-v1";
const PREFIX = "/offline-docs/";

export const offlineDocUrl = (id: string) => `${PREFIX}${id}`;

const hasCaches = () => typeof window !== "undefined" && "caches" in window;

/** Ids of the documents this device holds offline. */
export async function cachedDocIds(): Promise<Set<string>> {
  if (!hasCaches()) return new Set();
  const cache = await caches.open(DOCS_CACHE);
  const keys = await cache.keys();
  return new Set(keys.map((r) => new URL(r.url).pathname.slice(PREFIX.length)));
}

/** Downloads one file from its signed URL and stores it under its offline URL. */
export async function cacheDoc(id: string, signedUrl: string, mimeType: string | null): Promise<void> {
  if (!hasCaches()) return;
  const res = await fetch(signedUrl);
  if (!res.ok) throw new Error(`download failed: ${res.status}`);
  const blob = await res.blob();
  const cache = await caches.open(DOCS_CACHE);
  await cache.put(
    offlineDocUrl(id),
    new Response(blob, {
      headers: {
        "Content-Type": mimeType || blob.type || "application/octet-stream",
        "Content-Length": String(blob.size),
      },
    }),
  );
}

export async function uncacheDoc(id: string): Promise<void> {
  if (!hasCaches()) return;
  const cache = await caches.open(DOCS_CACHE);
  await cache.delete(offlineDocUrl(id));
}

/** Asks the service worker to refresh its stored copy of these pages (and the scripts they load). */
export function warmPages(paths: string[]): void {
  if (typeof navigator === "undefined" || !navigator.serviceWorker?.controller) return;
  navigator.serviceWorker.controller.postMessage({ type: "warm", paths });
}

/** The read-only views of a trip kept available offline, as sections of /t/<tripId>. */
export const OFFLINE_SECTIONS = ["", "/pool", "/stays", "/documents", "/expenses", "/timeline", "/print"];
