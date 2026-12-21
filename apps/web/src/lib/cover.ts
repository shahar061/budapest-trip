import type { TripStop } from "@trip/core";

/** The trip header's photo, as kept in `trips.cover_photo`. */
export type CoverPhoto = {
  /** Unsplash's photo id. */
  id: string;
  /** The image itself, hotlinked from Unsplash as its guidelines require, sized for a phone header. */
  url: string;
  /** The photo's average color, shown while it loads. */
  color: string | null;
  author: string;
  /** The photographer's Unsplash profile, with the referral params the guidelines ask for. */
  authorUrl: string;
  /** The photo's Unsplash page, likewise. */
  link: string;
};

type UnsplashPhoto = {
  id: string;
  color: string | null;
  urls: { raw: string };
  links: { html: string; download_location: string };
  user: { name: string; links: { html: string } };
};

const API = "https://api.unsplash.com";
/** Unsplash asks apps to credit with utm_source=<app name>&utm_medium=referral. */
const UTM = "utm_source=trips_app&utm_medium=referral";

const withUtm = (url: string) => `${url}${url.includes("?") ? "&" : "?"}${UTM}`;

/**
 * The stop's city name in English, for the photo search: Unsplash finds far more for "Budapest"
 * than for "בודפשט". Open-Meteo's geocoder (the one /setup uses) gives the same place in English;
 * the right one is in the same country, near the stop. Falls back to the stored name.
 */
export async function englishName(stop: TripStop): Promise<string> {
  if (/^[\p{Script=Latin}\s\-'.,]+$/u.test(stop.destination)) return stop.destination;
  try {
    const url = new URL("https://geocoding-api.open-meteo.com/v1/search");
    url.searchParams.set("name", stop.destination);
    url.searchParams.set("count", "10");
    url.searchParams.set("language", "en");
    url.searchParams.set("format", "json");
    const res = await fetch(url, { signal: AbortSignal.timeout(6_000) });
    if (!res.ok) return stop.destination;
    const body = (await res.json()) as {
      results?: { name: string; latitude: number; longitude: number; country_code?: string }[];
    };
    const near = (body.results ?? [])
      .filter((r) => !stop.countryCode || r.country_code?.toUpperCase() === stop.countryCode)
      .map((r) => ({ name: r.name, d: Math.hypot(r.latitude - stop.lat, r.longitude - stop.lng) }))
      .sort((a, b) => a.d - b.d)[0];
    return near && near.d < 0.5 ? near.name : stop.destination;
  } catch {
    return stop.destination;
  }
}

/**
 * A landscape photo of `place` from Unsplash, other than `skip` (the one shown now, for "another
 * photo"). Picks at random among the most relevant results so a reshuffle shows something new.
 * Null when Unsplash has nothing. Tells Unsplash the photo is used, as its API guidelines require.
 */
export async function findCoverPhoto(place: string, accessKey: string, skip?: string | null): Promise<CoverPhoto | null> {
  const headers = { Authorization: `Client-ID ${accessKey}`, "Accept-Version": "v1" };
  const url = new URL(`${API}/search/photos`);
  url.searchParams.set("query", place);
  url.searchParams.set("orientation", "landscape");
  url.searchParams.set("content_filter", "high");
  url.searchParams.set("per_page", "20");
  const res = await fetch(url, { headers, signal: AbortSignal.timeout(8_000) });
  if (!res.ok) throw new Error(`unsplash search HTTP ${res.status}`);
  const results = ((await res.json()) as { results?: UnsplashPhoto[] }).results ?? [];
  const pool = results.filter((p) => p.id !== skip);
  if (pool.length === 0) return null;
  const photo = pool[Math.floor(Math.random() * pool.length)];

  // The "download" ping counts the use for the photographer. Its failure doesn't stop the header.
  fetch(photo.links.download_location, { headers, signal: AbortSignal.timeout(5_000) }).catch(() => {});

  const image = new URL(photo.urls.raw);
  image.searchParams.set("w", "1200");
  image.searchParams.set("q", "75");
  image.searchParams.set("fit", "crop");
  image.searchParams.set("auto", "format");
  return {
    id: photo.id,
    url: image.href,
    color: photo.color,
    author: photo.user.name,
    authorUrl: withUtm(photo.user.links.html),
    link: withUtm(photo.links.html),
  };
}
