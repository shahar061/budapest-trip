"use client";

import { useEffect, useRef } from "react";
import maplibregl, { type GeoJSONSource, type LngLatLike } from "maplibre-gl";
import "maplibre-gl/dist/maplibre-gl.css";
import type { FeatureCollection } from "geojson";
import type { LegSection, TripDestination } from "@trip/core";
import { useTripData } from "@/lib/trip-data";

export type MapStop = { id: string; n: number; name: string; lat: number; lng: number };
/** `paths`: the real route of a leg, keyed by the stop it arrives at. Other legs are a straight dashed line. */
export type MapDay = { day: string; color: string; stops: MapStop[]; paths?: Record<string, LegSection[]> };
export type MapPoolPlace = { id: string; name: string; lat: number; lng: number };
export type LatLng = { lat: number; lng: number };
/** A hotel, drawn as a house pin above the day's stops. */
export type MapHome = { id: string; name: string; lat: number; lng: number; color: string };

export type TripMapProps = {
  /** Days to draw: numbered pins joined by a dashed line in the day's colour. */
  days?: MapDay[];
  /** Pool places not on the schedule, drawn as hollow rings. */
  pool?: MapPoolPlace[];
  /** Hotels to show as house pins. */
  homes?: MapHome[];
  /** Location-picking mode (add-place form): a click moves the marker. */
  pick?: { value: LatLng | null; onPick: (v: LatLng) => void };
  /** Re-fit the view whenever this changes. */
  fitKey?: string;
  className?: string;
};

const STYLE = "https://tiles.openfreemap.org/styles/liberty";

/**
 * Where the map opens: the destination's center at street level, or its whole box when the
 * destination is a region or country rather than a city (box over about 60 km across).
 */
function initialView(d: TripDestination): { center: LngLatLike; zoom: number } | { bounds: [number, number, number, number] } {
  if (d.bbox) {
    const [w, s, e, n] = d.bbox;
    const kmPerDegree = 111;
    const widthKm = (e - w) * kmPerDegree * Math.cos((d.lat * Math.PI) / 180);
    const heightKm = (n - s) * kmPerDegree;
    if (widthKm > 60 || heightKm > 60) return { bounds: d.bbox };
  }
  return { center: [d.lng, d.lat], zoom: 12.5 };
}

type FC = FeatureCollection;

function toGeo(days: MapDay[], pool: MapPoolPlace[]) {
  const stops: FC = {
    type: "FeatureCollection",
    features: days.flatMap((d) =>
      d.stops.map((s) => ({
        type: "Feature" as const,
        geometry: { type: "Point" as const, coordinates: [s.lng, s.lat] },
        properties: { id: s.id, n: String(s.n), name: s.name, color: d.color },
      })),
    ),
  };
  const routes: FC = {
    type: "FeatureCollection",
    features: days.flatMap((d) =>
      d.stops.slice(1).filter((s) => !d.paths?.[s.id]).map((s) => {
        const prev = d.stops[d.stops.indexOf(s) - 1];
        return {
          type: "Feature" as const,
          geometry: { type: "LineString" as const, coordinates: [[prev.lng, prev.lat], [s.lng, s.lat]] },
          properties: { color: d.color },
        };
      }),
    ),
  };
  // Real paths: rides in the line's colour, walks and drives in the day's colour (walks dotted).
  const paths: FC = {
    type: "FeatureCollection",
    features: days.flatMap((d) =>
      Object.values(d.paths ?? {}).flat().filter((x) => x.path.length > 1).map((x) => ({
        type: "Feature" as const,
        geometry: { type: "LineString" as const, coordinates: x.path },
        properties: { color: x.line?.color ?? d.color, walk: x.kind === "walk" },
      })),
    ),
  };
  const rings: FC = {
    type: "FeatureCollection",
    features: pool.map((p) => ({
      type: "Feature" as const,
      geometry: { type: "Point" as const, coordinates: [p.lng, p.lat] },
      properties: { id: p.id, name: p.name },
    })),
  };
  return { stops, routes, paths, rings };
}

/** MapLibre GL on OpenFreeMap tiles (no API key). Browser-only: load it through `TripMapLazy`. */
const NO_HOMES: MapHome[] = [];

export default function TripMap({ days = [], pool = [], homes = NO_HOMES, pick, fitKey, className }: TripMapProps) {
  const el = useRef<HTMLDivElement>(null);
  const map = useRef<maplibregl.Map | null>(null);
  const ready = useRef(false);
  const marker = useRef<maplibregl.Marker | null>(null);
  const homeMarkers = useRef<maplibregl.Marker[]>([]);
  const { destination } = useTripData();
  const latest = useRef({ days, pool, pick });
  // Keep the latest props for map event handlers, which are registered once.
  useEffect(() => {
    latest.current = { days, pool, pick };
  });

  // Create the map once.
  useEffect(() => {
    if (!el.current) return;
    const m = new maplibregl.Map({
      container: el.current,
      style: STYLE,
      ...(pick?.value ? { center: [pick.value.lng, pick.value.lat] as LngLatLike, zoom: 12.5 } : initialView(destination)),
      attributionControl: { compact: true },
    });
    map.current = m;
    m.addControl(new maplibregl.NavigationControl({ showCompass: false }), "top-left");

    m.on("load", () => {
      const g = toGeo(latest.current.days, latest.current.pool);
      m.addSource("routes", { type: "geojson", data: g.routes });
      m.addSource("paths", { type: "geojson", data: g.paths });
      m.addSource("stops", { type: "geojson", data: g.stops });
      m.addSource("rings", { type: "geojson", data: g.rings });
      m.addLayer({
        id: "routes", type: "line", source: "routes",
        paint: { "line-color": ["get", "color"], "line-width": 3, "line-dasharray": [2, 1.5], "line-opacity": 0.85 },
        layout: { "line-cap": "round", "line-join": "round" },
      });
      m.addLayer({
        id: "paths-casing", type: "line", source: "paths", filter: ["!", ["get", "walk"]],
        paint: { "line-color": "#FFFFFF", "line-width": 7, "line-opacity": 0.9 },
        layout: { "line-cap": "round", "line-join": "round" },
      });
      m.addLayer({
        id: "paths", type: "line", source: "paths", filter: ["!", ["get", "walk"]],
        paint: { "line-color": ["get", "color"], "line-width": 4.5 },
        layout: { "line-cap": "round", "line-join": "round" },
      });
      m.addLayer({
        id: "paths-walk", type: "line", source: "paths", filter: ["get", "walk"],
        paint: { "line-color": ["get", "color"], "line-width": 3.5, "line-dasharray": [0.1, 1.8] },
        layout: { "line-cap": "round", "line-join": "round" },
      });
      m.addLayer({
        id: "rings", type: "circle", source: "rings",
        paint: { "circle-radius": 7, "circle-color": "rgba(255,255,255,0.6)", "circle-stroke-color": "#55627A", "circle-stroke-width": 2 },
      });
      m.addLayer({
        id: "stops", type: "circle", source: "stops",
        paint: { "circle-radius": 12, "circle-color": ["get", "color"], "circle-stroke-color": "#FFFFFF", "circle-stroke-width": 2 },
      });
      m.addLayer({
        id: "stop-numbers", type: "symbol", source: "stops",
        layout: { "text-field": ["get", "n"], "text-font": ["Noto Sans Bold"], "text-size": 12, "text-allow-overlap": true, "text-ignore-placement": true },
        paint: { "text-color": "#FFFFFF" },
      });

      for (const layer of ["stops", "rings"]) {
        m.on("click", layer, (e) => {
          const f = e.features?.[0];
          if (!f || latest.current.pick) return;
          new maplibregl.Popup({ closeButton: false, offset: 12 })
            .setLngLat(e.lngLat)
            .setText(String(f.properties?.name ?? ""))
            .addTo(m);
        });
        m.on("mouseenter", layer, () => { m.getCanvas().style.cursor = "pointer"; });
        m.on("mouseleave", layer, () => { m.getCanvas().style.cursor = ""; });
      }
      ready.current = true;
      fit(m, latest.current.days, latest.current.pool);
    });

    m.on("click", (e) => latest.current.pick?.onPick({ lat: e.lngLat.lat, lng: e.lngLat.lng }));

    return () => {
      ready.current = false;
      m.remove();
      map.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps -- created once; later props flow through `latest`.
  }, []);

  // Push new data into the sources.
  useEffect(() => {
    const m = map.current;
    if (!m || !ready.current) return;
    const g = toGeo(days, pool);
    (m.getSource("routes") as GeoJSONSource | undefined)?.setData(g.routes);
    (m.getSource("paths") as GeoJSONSource | undefined)?.setData(g.paths);
    (m.getSource("stops") as GeoJSONSource | undefined)?.setData(g.stops);
    (m.getSource("rings") as GeoJSONSource | undefined)?.setData(g.rings);
  }, [days, pool]);

  useEffect(() => {
    const m = map.current;
    if (m && ready.current) fit(m, latest.current.days, latest.current.pool);
  }, [fitKey]);

  // Hotels: DOM markers, so the house icon needs no font glyphs and sits above the circle layers.
  const homesKey = homes.map((h) => `${h.id}:${h.lat},${h.lng}:${h.color}:${h.name}`).join("|");
  useEffect(() => {
    const m = map.current;
    if (!m) return;
    homeMarkers.current.forEach((mk) => mk.remove());
    homeMarkers.current = homes.map((h) => {
      const node = document.createElement("div");
      node.setAttribute("role", "img");
      node.setAttribute("aria-label", h.name);
      node.title = h.name;
      node.style.cssText = `width:34px;height:34px;border-radius:10px;background:#10173a;border:2.5px solid ${h.color};display:flex;align-items:center;justify-content:center;box-shadow:0 4px 10px -3px rgb(16 23 58 / .5)`;
      node.innerHTML = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#FFB020" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 11l9-7 9 7v9H3zM10 20v-5h4v5"/></svg>';
      return new maplibregl.Marker({ element: node })
        .setLngLat([h.lng, h.lat])
        .setPopup(new maplibregl.Popup({ closeButton: false, offset: 18 }).setText(h.name))
        .addTo(m);
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps -- keyed by content, not identity.
  }, [homesKey]);

  useEffect(() => () => homeMarkers.current.forEach((mk) => mk.remove()), []);

  // The picked location's marker.
  const pickLat = pick?.value?.lat;
  const pickLng = pick?.value?.lng;
  useEffect(() => {
    const m = map.current;
    if (!m) return;
    if (pickLat === undefined || pickLng === undefined) {
      marker.current?.remove();
      marker.current = null;
      return;
    }
    if (!marker.current) {
      marker.current = new maplibregl.Marker({ color: "#0E7C74", draggable: true })
        .setLngLat([pickLng, pickLat])
        .addTo(m);
      marker.current.on("dragend", () => {
        const p = marker.current!.getLngLat();
        latest.current.pick?.onPick({ lat: p.lat, lng: p.lng });
      });
    } else {
      marker.current.setLngLat([pickLng, pickLat]);
    }
  }, [pickLat, pickLng]);

  return <div ref={el} dir="ltr" className={className ?? "h-full w-full"} />;
}

function fit(m: maplibregl.Map, days: MapDay[], pool: MapPoolPlace[]) {
  const pts: [number, number][] = days.flatMap((d) => d.stops.map((s) => [s.lng, s.lat] as [number, number]));
  // Fall back to the pool only when no day has stops, so the view stays on the route.
  const all = pts.length ? pts : pool.map((p) => [p.lng, p.lat] as [number, number]);
  if (all.length === 0) return;
  if (all.length === 1) {
    m.easeTo({ center: all[0], zoom: 14 });
    return;
  }
  const b = new maplibregl.LngLatBounds(all[0], all[0]);
  all.forEach((p) => b.extend(p));
  m.fitBounds(b, { padding: 48, maxZoom: 15, duration: 600 });
}
