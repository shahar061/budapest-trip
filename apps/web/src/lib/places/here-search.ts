import type { PlaceMatch } from "@/lib/places/matcher";

/** HERE Geocoding & Search v7, Discover: free text ("Premier Inn London City") near a point. */
const DISCOVER_URL = "https://discover.search.hereapi.com/v1/discover";

type HereItem = {
  id?: string;
  title?: string;
  resultType?: string;
  address?: { label?: string; street?: string; houseNumber?: string; district?: string; city?: string };
  position?: { lat: number; lng: number };
};

/** Short address: street and number, district or city; else HERE's full label without the title. */
function shortAddress(i: HereItem): string | null {
  const a = i.address;
  if (!a) return null;
  const street = [a.street, a.houseNumber].filter(Boolean).join(" ");
  const parts = [street, a.district ?? a.city].filter(Boolean);
  if (parts.length) return parts.join(", ");
  return a.label ?? null;
}

/** Up to `limit` places matching `q`, ranked around `near` (the trip city's centre). */
export async function hereDiscover(
  q: string,
  near: { lat: number; lng: number },
  apiKey: string,
  opts: { limit?: number } = {},
): Promise<PlaceMatch[]> {
  const params = new URLSearchParams({
    q,
    at: `${near.lat.toFixed(5)},${near.lng.toFixed(5)}`,
    limit: String(opts.limit ?? 6),
    lang: "en",
    apiKey,
  });
  const res = await fetch(`${DISCOVER_URL}?${params}`, { signal: AbortSignal.timeout(8_000) });
  if (!res.ok) throw new Error(`here discover HTTP ${res.status}`);
  const body = (await res.json()) as { items?: HereItem[] };
  return (body.items ?? [])
    .filter((i) => i.position && i.title)
    .map((i) => ({
      name: i.title!,
      address: shortAddress(i),
      lat: i.position!.lat,
      lng: i.position!.lng,
      ref: `here:${i.id ?? `${i.position!.lat},${i.position!.lng}`}`,
    }));
}
