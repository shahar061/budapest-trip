import { decode } from "@here/flexpolyline";
import type { LegQuery, LegSection, RouteLeg } from "@trip/core";

/**
 * Routes from HERE: Public Transit API v8 for metro/bus/tram, Routing API v8 for walking and
 * driving. The free base plan covers 5,000 transit and 30,000 car/walk routes a month.
 */
const TRANSIT_URL = "https://transit.router.hereapi.com/v8/routes";
const ROUTER_URL = "https://router.hereapi.com/v8/routes";

type HerePlace = { name?: string; location?: { lat: number; lng: number } };
type HereSection = {
  type: string;
  departure?: { time?: string; place?: HerePlace };
  arrival?: { time?: string; place?: HerePlace };
  summary?: { duration?: number; length?: number };
  travelSummary?: { duration?: number; length?: number };
  polyline?: string;
  transport?: { mode?: string; name?: string; shortName?: string; headsign?: string; color?: string; textColor?: string };
  intermediateStops?: unknown[];
  attributions?: { text?: string; href?: string }[];
};
type HereResponse = { routes?: { sections?: HereSection[] }[]; notices?: { code?: string; title?: string }[] };

export class RoutingError extends Error {
  constructor(message: string, readonly status: number) {
    super(message);
  }
}

const ll = (p: { lat: number; lng: number }) => `${p.lat.toFixed(6)},${p.lng.toFixed(6)}`;

function path(encoded: string | undefined): [number, number][] {
  if (!encoded) return [];
  try {
    return decode(encoded).polyline.map(([lat, lng]) => [Number(lng.toFixed(6)), Number(lat.toFixed(6))]);
  } catch {
    return [];
  }
}

/** Seconds between two ISO times, or null. */
function secondsBetween(a?: string, b?: string): number | null {
  if (!a || !b) return null;
  const s = (Date.parse(b) - Date.parse(a)) / 1000;
  return Number.isFinite(s) && s >= 0 ? s : null;
}

function toSection(s: HereSection, mode: LegQuery["mode"]): LegSection {
  const stats = s.travelSummary ?? s.summary ?? {};
  const isTransit = s.type === "transit";
  const kind: LegSection["kind"] = isTransit ? "transit" : s.type === "pedestrian" ? "walk" : mode === "car" ? "car" : "walk";
  const t = s.transport;
  return {
    kind,
    durationSec: stats.duration ?? secondsBetween(s.departure?.time, s.arrival?.time) ?? 0,
    lengthM: stats.length ?? null,
    from: s.departure?.place?.name ?? null,
    to: s.arrival?.place?.name ?? null,
    departure: s.departure?.time ?? null,
    arrival: s.arrival?.time ?? null,
    line: isTransit && t
      ? {
          name: t.shortName || t.name || t.mode || "",
          headsign: t.headsign ?? null,
          mode: t.mode ?? "bus",
          color: t.color ?? null,
          textColor: t.textColor ?? null,
        }
      : null,
    stops: isTransit ? (s.intermediateStops?.length ?? 0) + 1 : null,
    path: path(s.polyline),
  };
}

/** The best route for one leg, or null when HERE has none (e.g. no transit data for the city). */
export async function fetchHereLeg(q: LegQuery, apiKey: string): Promise<RouteLeg | null> {
  const params = new URLSearchParams({ origin: ll(q.from), destination: ll(q.to), apiKey });
  let url: string;
  if (q.mode === "transit") {
    params.set("return", "polyline,travelSummary,intermediate");
    if (q.arrive) params.set("arrivalTime", q.arrive);
    else if (q.depart) params.set("departureTime", q.depart);
    url = `${TRANSIT_URL}?${params}`;
  } else {
    params.set("transportMode", q.mode === "car" ? "car" : "pedestrian");
    params.set("return", "summary,polyline");
    // Typical traffic rather than the traffic right now: the leg is planned, not driven yet.
    params.set("departureTime", "any");
    url = `${ROUTER_URL}?${params}`;
  }

  const res = await fetch(url, { cache: "no-store", signal: AbortSignal.timeout(10_000) });
  if (res.status === 401 || res.status === 403) throw new RoutingError("HERE rejected the API key", 502);
  if (res.status === 429) throw new RoutingError("HERE rate limit", 429);
  if (!res.ok) throw new RoutingError(`HERE answered ${res.status}`, 502);
  const body = (await res.json()) as HereResponse;
  const sections = body.routes?.[0]?.sections;
  if (!sections?.length) return null;

  const legSections = sections.map((s) => toSection(s, q.mode));
  const departure = sections[0].departure?.time ?? null;
  const arrival = sections.at(-1)?.arrival?.time ?? null;
  const total = secondsBetween(departure ?? undefined, arrival ?? undefined) ?? legSections.reduce((n, s) => n + s.durationSec, 0);
  const lengths = legSections.map((s) => s.lengthM);
  const seen = new Set<string>();
  const attributions = sections.flatMap((s) => s.attributions ?? []).flatMap((a) => {
    if (!a.text || seen.has(a.text)) return [];
    seen.add(a.text);
    return [{ text: a.text, href: a.href ?? null }];
  });

  return {
    mode: q.mode,
    durationSec: total,
    lengthM: lengths.every((l) => l != null) ? lengths.reduce<number>((n, l) => n + (l ?? 0), 0) : null,
    // Walking and driving were asked for "any" time, so their clock times mean nothing.
    departure: q.mode === "transit" ? departure : null,
    arrival: q.mode === "transit" ? arrival : null,
    sections: q.mode === "transit" ? legSections : legSections.map((s) => ({ ...s, departure: null, arrival: null })),
    attributions,
  };
}
