import { cache } from "react";
import { notFound } from "next/navigation";
import type { CoverPhoto } from "@/lib/cover";
import { createClient } from "@/lib/supabase/server";
import { tripStopSchema, type Expense, type ItineraryItem, type Place, type TripDestination, type TripDocument, type TripStop } from "@trip/core";

export { tripDays } from "@/lib/days";

export type Trip = {
  id: string;
  name: string;
  start_date: string;
  end_date: string;
  destination: string;
  country_code: string | null;
  lat: number;
  lng: number;
  bbox: number[] | null;
  timezone: string;
  local_currency: string;
  home_currency: string;
  /** The route in order. Null on trips from before multi-city trips: the row itself is the one stop. */
  stops: unknown;
  /** The header's photo (CoverPhoto in lib/cover.ts), or null until someone first opens the trip. */
  cover_photo: CoverPhoto | null;
};

const TRIP_COLUMNS =
  "id, name, start_date, end_date, destination, country_code, lat, lng, bbox, timezone, local_currency, home_currency, stops, cover_photo";

/** The trip's cities in route order. */
export function tripStops(trip: Trip): TripStop[] {
  const stored = tripStopSchema.array().min(1).safeParse(trip.stops);
  if (stored.success) return stored.data;
  const bbox = trip.bbox?.length === 4 ? (trip.bbox as [number, number, number, number]) : null;
  return [{ destination: trip.destination, countryCode: trip.country_code ?? "", lat: trip.lat, lng: trip.lng, bbox }];
}

/** The trip row in the shape client components get. */
export function tripDestination(trip: Trip): TripDestination {
  const bbox = trip.bbox?.length === 4 ? (trip.bbox as [number, number, number, number]) : null;
  return {
    stops: tripStops(trip),
    destination: trip.destination,
    countryCode: trip.country_code ?? "",
    lat: trip.lat,
    lng: trip.lng,
    bbox,
    timezone: trip.timezone,
    localCurrency: trip.local_currency,
    homeCurrency: trip.home_currency,
  };
}

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function loadFailed(what: string, error: { message: string }, tripId?: string): never {
  console.error(`${what} failed`, { tripId, error: error.message });
  throw new Error(`${what} failed: ${error.message}`);
}

/**
 * One trip, read with the user's own client, so RLS hides trips they are not a member of.
 * Null when it does not exist or is not theirs. Throws on a query error, so an outage shows the
 * error page instead of a false "not found".
 */
export const findTrip = cache(async (tripId: string): Promise<Trip | null> => {
  if (!UUID_RE.test(tripId)) return null;
  const supabase = await createClient();
  const { data, error } = await supabase.from("trips").select(TRIP_COLUMNS).eq("id", tripId).maybeSingle();
  if (error) loadFailed("load trip", error, tripId);
  return data;
});

/** The trip a /t/[tripId] page shows. Not found, or not a member: the 404 page. */
export async function getTrip(tripId: string): Promise<Trip> {
  const trip = await findTrip(tripId);
  if (!trip) notFound();
  return trip;
}

export type TripSummary = Pick<Trip, "id" | "name" | "destination" | "start_date" | "end_date">;

/** Every trip the signed-in user belongs to, latest start first. Throws on a query error. */
export const listTrips = cache(async (): Promise<TripSummary[]> => {
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("trips")
    .select("id, name, destination, start_date, end_date")
    .order("start_date", { ascending: false });
  if (error) loadFailed("list trips", error);
  return data;
});

export type DeletedTrip = TripSummary & {
  /** When the creator deleted it. */
  deleted_at: string;
  /** When the daily cleanup removes it for good, 30 days after deleted_at. */
  purge_at: string;
};

/**
 * The signed-in user's deleted trips that can still be restored, latest first. Only a trip's
 * creator deletes it, so these are always trips they created. Empty on a query error: the list
 * only feeds a link and the restore page, which then shows nothing to restore.
 */
export const listDeletedTrips = cache(async (): Promise<DeletedTrip[]> => {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("deleted_trips");
  if (error) {
    console.error("list deleted trips failed", { error: error.message });
    return [];
  }
  return (data ?? []) as DeletedTrip[];
});

/** Whether the signed-in user created the trip, and so deletes it rather than leaving it. */
export async function isTripCreator(tripId: string): Promise<boolean> {
  const supabase = await createClient();
  const [{ data: trip }, { data: claims }] = await Promise.all([
    supabase.from("trips").select("created_by").eq("id", tripId).maybeSingle(),
    supabase.auth.getClaims(),
  ]);
  return !!trip && trip.created_by === claims?.claims.sub;
}

const PLACE_COLUMNS =
  "id, trip_id, name, category, address, lat, lng, url, opening_hours, price, notes, source, created_at";
const ITEM_COLUMNS =
  "id, trip_id, day, start_time, duration_minutes, sort_order, kind, place_id, title, notes, travel_mode, created_at";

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
  "id, trip_id, kind, title, storage_path, mime_type, size_bytes, relevant_on, itinerary_item_id, stay_id, is_sensitive, available_offline, uploaded_by, created_at";

/** The trip's documents (metadata only; files are opened through signed URLs on the client). */
export async function getDocuments(tripId: string): Promise<TripDocument[]> {
  const supabase = await createClient();
  const { data, error } = await supabase.from("documents").select(DOCUMENT_COLUMNS).eq("trip_id", tripId).order("created_at");
  if (error) console.error("load documents failed", { tripId, error: error.message });
  return (data ?? []) as TripDocument[];
}

const EXPENSE_COLUMNS =
  "id, trip_id, amount, currency, rate_to_home, category, description, paid_by, spent_on, place_id, itinerary_item_id, stay_id, is_shared, created_at";

export type Member = { user_id: string; display_name: string | null };

/** The trip's expenses, its two members and the signed-in user's id. */
export async function getExpensesData(
  tripId: string,
): Promise<{ expenses: Expense[]; members: Member[]; me: string | null }> {
  const supabase = await createClient();
  const [expenses, members, claims] = await Promise.all([
    supabase.from("expenses").select(EXPENSE_COLUMNS).eq("trip_id", tripId).order("created_at"),
    supabase.from("trip_members").select("user_id, display_name").eq("trip_id", tripId).is("removed_at", null).order("created_at"),
    supabase.auth.getClaims(),
  ]);
  if (expenses.error) console.error("load expenses failed", { tripId, error: expenses.error.message });
  if (members.error) console.error("load members failed", { tripId, error: members.error.message });
  return {
    expenses: (expenses.data ?? []) as Expense[],
    members: (members.data ?? []) as Member[],
    me: claims.data?.claims.sub ?? null,
  };
}

/** Names of the people on the trip, in the order they joined. Empty on a query error: they only decorate the top bar. */
export async function getTravelerNames(tripId: string): Promise<string[]> {
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("trip_members").select("display_name").eq("trip_id", tripId).is("removed_at", null).order("created_at");
  if (error) console.error("load traveler names failed", { tripId, error: error.message });
  return (data ?? []).flatMap((m) => (m.display_name ? [m.display_name as string] : []));
}
