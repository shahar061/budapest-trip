/*
 * Offline support for the trip planner. Hand-written, no build step.
 *
 * - Pages (HTML navigations): network first; each good response is stored under its own path, and
 *   served when the network is down. Trip screens live under /t/<tripId>/…, so each trip's pages are
 *   stored apart, and an offline miss falls back only to the same trip's schedule, never another
 *   trip's. "/" (the trip list, which redirects when there is one trip) goes offline to the trip
 *   opened last. The app's client warms the open trip's read-only views (OFFLINE_SECTIONS in
 *   lib/offline/docs-cache.ts), together with the scripts and styles those pages load.
 * - /_next/static/*: cache first (file names are content hashed).
 * - /offline-docs/<id>: documents marked "available offline", stored by the page itself
 *   (lib/offline/docs-cache.ts). Cache only.
 * - RSC fetches are left to the network. When one fails, Next falls back to a full navigation,
 *   which the page cache answers.
 */
const PAGES = "trip-pages-v2"; // v2: pages keyed by /t/<tripId>/…
const STATIC = "trip-static-v1";
const DOCS_CACHE = "trip-docs-v1"; // Must match lib/offline/docs-cache.ts.
const KEEP = [PAGES, STATIC, DOCS_CACHE];
const NO_STORE = ["/login", "/auth", "/api", "/setup"];
const STATIC_RE = /\/_next\/static\/[^"'\s)\\]+/g;
const TRIP_RE = /^\/t\/([^/]+)/;
/** Key in PAGES holding the path of the trip opened last (where "/" goes offline). */
const LAST_TRIP = "/__last-trip";

self.addEventListener("install", () => self.skipWaiting());

self.addEventListener("activate", (event) => {
  event.waitUntil(
    (async () => {
      for (const name of await caches.keys()) if (!KEEP.includes(name)) await caches.delete(name);
      await self.clients.claim();
    })(),
  );
});

const storable = (path) => !NO_STORE.some((p) => path === p || path.startsWith(`${p}/`));
const isHtml = (res) => (res.headers.get("content-type") || "").includes("text/html");
/** "/t/<id>" for any page of a trip, else null. */
const tripRoot = (path) => {
  const m = path.match(TRIP_RE);
  return m ? `/t/${m[1]}` : null;
};

async function rememberTrip(cache, path) {
  const root = tripRoot(path);
  if (root) await cache.put(LAST_TRIP, new Response(root));
}

async function cacheStatic(urls) {
  const cache = await caches.open(STATIC);
  await Promise.all(
    [...urls].map(async (url) => {
      if (await cache.match(url)) return;
      try {
        const res = await fetch(url);
        if (res.ok) await cache.put(url, res);
      } catch {
        /* next warm-up retries */
      }
    }),
  );
}

/** Fetches a page fresh, stores it, and stores every static file it references. */
async function warm(path) {
  try {
    const res = await fetch(path, { credentials: "same-origin", cache: "no-store" });
    if (!res.ok || res.redirected || !isHtml(res)) return;
    const html = await res.clone().text();
    const cache = await caches.open(PAGES);
    await cache.put(path, res);
    await rememberTrip(cache, path);
    await cacheStatic(new Set(html.match(STATIC_RE) || []));
  } catch {
    /* offline: keep what we have */
  }
}

self.addEventListener("message", (event) => {
  const data = event.data || {};
  if (data.type === "warm" && Array.isArray(data.paths)) {
    event.waitUntil(Promise.all(data.paths.filter((p) => typeof p === "string" && storable(p)).map(warm)));
  }
});

async function page(request, path) {
  try {
    const res = await fetch(request);
    if (res.ok && !res.redirected && isHtml(res) && storable(path)) {
      const copy = res.clone();
      caches.open(PAGES).then(async (c) => {
        await c.put(path, copy);
        await rememberTrip(c, path);
      });
    }
    return res;
  } catch {
    const cache = await caches.open(PAGES);
    if (path === "/") {
      const last = await cache.match(LAST_TRIP);
      if (last) return Response.redirect(await last.text(), 302);
    }
    const root = tripRoot(path);
    const hit = (await cache.match(path)) || (root && (await cache.match(root)));
    if (hit) return hit;
    return new Response(
      '<!doctype html><html lang="he" dir="rtl"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">' +
        '<title>אין חיבור</title><body style="font-family:sans-serif;padding:2rem;text-align:center;color:#14213D;background:#F3F5F8">' +
        "<h1>אין חיבור</h1><p>הדף הזה עוד לא נשמר במכשיר. פתחו אותו פעם אחת עם חיבור.</p></body></html>",
      { status: 503, headers: { "Content-Type": "text/html; charset=utf-8" } },
    );
  }
}

async function staticFile(request) {
  const cache = await caches.open(STATIC);
  const hit = await cache.match(request);
  if (hit) return hit;
  const res = await fetch(request);
  if (res.ok) cache.put(request, res.clone());
  return res;
}

async function offlineDoc(path) {
  const hit = await (await caches.open(DOCS_CACHE)).match(path);
  return hit || new Response("Not stored on this device", { status: 404 });
}

self.addEventListener("fetch", (event) => {
  const { request } = event;
  if (request.method !== "GET") return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  if (url.pathname.startsWith("/offline-docs/")) return event.respondWith(offlineDoc(url.pathname));
  if (url.pathname.startsWith("/_next/static/")) return event.respondWith(staticFile(request));
  if (request.mode === "navigate" && !request.headers.has("RSC")) return event.respondWith(page(request, url.pathname));
});
