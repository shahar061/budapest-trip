"use client";

import { useTranslations } from "next-intl";
import { createContext, use, useCallback, useEffect, useMemo, useState } from "react";
import type { ItineraryItem, NewCustomItem, NewPlace, Place, TripDestination } from "@trip/core";
import { createClient } from "@/lib/supabase/client";

type Row = { id: string };

type TripData = {
  tripId: string;
  tripName: string;
  /** Where the trip goes: map center, timezone, currencies. */
  destination: TripDestination;
  days: string[];
  places: Place[];
  items: ItineraryItem[];
  /** Items of one day in display order. */
  itemsOfDay: (day: string) => ItineraryItem[];
  placeById: Map<string, Place>;
  addPlace: (input: NewPlace) => Promise<Place | null>;
  /** Shows places that something else just saved, without waiting for Realtime. */
  showPlaces: (saved: Place[]) => void;
  addPlaceToDay: (placeId: string, day: string, sortOrder?: number) => Promise<void>;
  addCustomItem: (day: string, input: NewCustomItem) => Promise<void>;
  updateItem: (id: string, patch: Partial<Pick<ItineraryItem, "day" | "sort_order" | "start_time" | "duration_minutes" | "notes" | "title" | "travel_mode">>) => Promise<void>;
  deleteItem: (id: string) => Promise<void>;
  error: string | null;
  clearError: () => void;
};

const Ctx = createContext<TripData | null>(null);

export function useTripData(): TripData {
  const v = use(Ctx);
  if (!v) throw new Error("useTripData must be used inside <TripDataProvider>");
  return v;
}

function upsert<T extends Row>(list: T[], row: T): T[] {
  const i = list.findIndex((r) => r.id === row.id);
  if (i === -1) return [...list, row];
  const next = list.slice();
  next[i] = { ...next[i], ...row };
  return next;
}

const remove = <T extends Row>(list: T[], id: string) => list.filter((r) => r.id !== id);

/**
 * Holds the trip's places and itinerary on the client, writes straight to Supabase (RLS scopes
 * every row to trip members) with optimistic updates, and listens to Realtime so the other phone's
 * edits show up without a refresh.
 */
export function TripDataProvider({
  tripId,
  tripName,
  destination,
  days,
  initialPlaces,
  initialItems,
  children,
}: {
  tripId: string;
  tripName: string;
  destination: TripDestination;
  days: string[];
  initialPlaces: Place[];
  initialItems: ItineraryItem[];
  children: React.ReactNode;
}) {
  const tc = useTranslations("common");
  const supabase = useMemo(() => createClient(), []);
  const [places, setPlaces] = useState(initialPlaces);
  const [items, setItems] = useState(initialItems);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const filter = `trip_id=eq.${tripId}`;
    const channel = supabase
      .channel(`trip:${tripId}`)
      .on("postgres_changes", { event: "INSERT", schema: "public", table: "places", filter }, (p) =>
        setPlaces((l) => upsert(l, p.new as Place)))
      .on("postgres_changes", { event: "UPDATE", schema: "public", table: "places", filter }, (p) =>
        setPlaces((l) => upsert(l, p.new as Place)))
      // Delete events can't be filtered and carry only the primary key; removing an unknown id is a no-op.
      .on("postgres_changes", { event: "DELETE", schema: "public", table: "places" }, (p) => {
        const id = (p.old as Partial<Row>).id;
        if (id) {
          setPlaces((l) => remove(l, id));
          setItems((l) => l.map((i) => (i.place_id === id ? { ...i, place_id: null } : i)));
        }
      })
      .on("postgres_changes", { event: "INSERT", schema: "public", table: "itinerary_items", filter }, (p) =>
        setItems((l) => upsert(l, p.new as ItineraryItem)))
      .on("postgres_changes", { event: "UPDATE", schema: "public", table: "itinerary_items", filter }, (p) =>
        setItems((l) => upsert(l, p.new as ItineraryItem)))
      .on("postgres_changes", { event: "DELETE", schema: "public", table: "itinerary_items" }, (p) => {
        const id = (p.old as Partial<Row>).id;
        if (id) setItems((l) => remove(l, id));
      })
      .subscribe();
    return () => {
      supabase.removeChannel(channel);
    };
  }, [supabase, tripId]);

  const fail = useCallback((what: string, err: { message: string }) => {
    console.error(`${what} failed`, { tripId, error: err.message });
    setError(tc("saveFailed"));
  }, [tripId, tc]);

  const itemsOfDay = useCallback(
    (day: string) => items.filter((i) => i.day === day).sort((a, b) => a.sort_order - b.sort_order),
    [items],
  );

  const placeById = useMemo(() => new Map(places.map((p) => [p.id, p])), [places]);

  const nextSortOrder = useCallback(
    (day: string) => {
      const list = itemsOfDay(day);
      return list.length ? list[list.length - 1].sort_order + 1000 : 1000;
    },
    [itemsOfDay],
  );

  const insertItem = useCallback(
    async (row: ItineraryItem) => {
      setItems((l) => upsert(l, row));
      const { error: err } = await supabase.from("itinerary_items").insert({
        id: row.id, trip_id: row.trip_id, day: row.day, start_time: row.start_time,
        duration_minutes: row.duration_minutes, sort_order: row.sort_order, kind: row.kind,
        place_id: row.place_id, title: row.title, notes: row.notes,
      });
      if (err) {
        setItems((l) => remove(l, row.id));
        fail("insert itinerary item", err);
      }
    },
    [supabase, fail],
  );

  const value: TripData = {
    tripId,
    tripName,
    destination,
    days,
    places,
    items,
    itemsOfDay,
    placeById,
    error,
    clearError: () => setError(null),

    addPlace: async (input) => {
      const row = {
        id: crypto.randomUUID(),
        trip_id: tripId,
        name: input.name,
        category: input.category,
        address: input.address ?? null,
        lat: input.lat ?? null,
        lng: input.lng ?? null,
        url: input.url ?? null,
        opening_hours: input.openingHours ? { text: input.openingHours } : null,
        price: input.price ?? null,
        notes: input.notes ?? null,
        source: "manual" as const,
      };
      const { data, error: err } = await supabase.from("places").insert(row).select().single();
      if (err) {
        fail("insert place", err);
        return null;
      }
      setPlaces((l) => upsert(l, data as Place));
      return data as Place;
    },

    showPlaces: (saved) => setPlaces((l) => saved.reduce(upsert, l)),

    addPlaceToDay: async (placeId, day, sortOrder) => {
      await insertItem({
        id: crypto.randomUUID(), trip_id: tripId, day, start_time: null, duration_minutes: null,
        sort_order: sortOrder ?? nextSortOrder(day), kind: "place", place_id: placeId, title: null,
        notes: null, travel_mode: null, created_at: new Date().toISOString(),
      });
    },

    addCustomItem: async (day, input) => {
      await insertItem({
        id: crypto.randomUUID(), trip_id: tripId, day, start_time: input.startTime ?? null,
        duration_minutes: input.durationMinutes ?? null, sort_order: nextSortOrder(day), kind: input.kind,
        place_id: null, title: input.title, notes: input.notes ?? null, travel_mode: null, created_at: new Date().toISOString(),
      });
    },

    updateItem: async (id, patch) => {
      const before = items.find((i) => i.id === id);
      if (!before) return;
      setItems((l) => upsert(l, { ...before, ...patch }));
      const { error: err } = await supabase.from("itinerary_items").update(patch).eq("id", id);
      if (err) {
        setItems((l) => upsert(l, before));
        fail("update itinerary item", err);
      }
    },

    deleteItem: async (id) => {
      const before = items.find((i) => i.id === id);
      setItems((l) => remove(l, id));
      const { error: err } = await supabase.from("itinerary_items").delete().eq("id", id);
      if (err) {
        if (before) setItems((l) => upsert(l, before));
        fail("delete itinerary item", err);
      }
    },
  };

  return (
    <Ctx value={value}>
      {children}
      {error && (
        <div role="alert" className="fixed inset-x-4 bottom-24 z-50 mx-auto flex max-w-md items-center justify-between gap-3 rounded-xl bg-ink px-4 py-3 text-sm text-white shadow-float md:bottom-6">
          {error}
          <button type="button" onClick={() => setError(null)} className="font-bold text-sun">{tc("close")}</button>
        </div>
      )}
    </Ctx>
  );
}
