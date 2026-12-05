import { cache } from "react";
import { createClient } from "@/lib/supabase/server";
import type { ItineraryItem, Place, TripDocument } from "@trip/core";

export { tripDays, dayLabel } from "@/lib/days";

export type Trip = {
  id: string;
  name: string;
  start_date: string;
  end_date: string;
};

/** The signed-in user's trip (the most recent one they belong to), or null. */
export const getCurrentTrip = cache(async (): Promise<Trip | null> => {
  const supabase = await createClient();
  const { data } = await supabase
    .from("trips")
    .select("id, name, start_date, end_date")
    .order("start_date", { ascending: false })
    .limit(1)
    .maybeSingle();
  return data;
});

const PLACE_COLUMNS =
  "id, trip_id, name, category, address, lat, lng, url, opening_hours, price, notes, source, created_at";
const ITEM_COLUMNS =
  "id, trip_id, day, start_time, duration_minutes, sort_order, kind, place_id, title, notes, created_at";

/** Everything the schedule, pool and map screens start from. Realtime keeps it fresh after that. */
export async function getTripData(tripId: string): Promise<{ places: Place[]; items: ItineraryItem[] }> {
  const supabase = await createClient();
  const [places, items] = await Promise.all([
    supabase.from("places").select(PLACE_COLUMNS).eq("trip_id", tripId).order("created_at"),
    supabase.from("itinerary_items").select(ITEM_COLUMNS).eq("trip_id", tripId).order("sort_order"),
  ]);
  if (places.error) console.error("load places failed", { tripId, error: places.error.message });
  if (items.error) console.error("load itinerary failed", { tripId, error: items.error.message });
  return { places: (places.data ?? []) as Place[], items: (items.data ?? []) as ItineraryItem[] };
}

const DOCUMENT_COLUMNS =
  "id, trip_id, kind, title, storage_path, mime_type, size_bytes, relevant_on, itinerary_item_id, is_sensitive, available_offline, uploaded_by, created_at";

/** The trip's documents (metadata only; files are opened through signed URLs on the client). */
export async function getDocuments(tripId: string): Promise<TripDocument[]> {
  const supabase = await createClient();
  const { data, error } = await supabase.from("documents").select(DOCUMENT_COLUMNS).eq("trip_id", tripId).order("created_at");
  if (error) console.error("load documents failed", { tripId, error: error.message });
  return (data ?? []) as TripDocument[];
}
