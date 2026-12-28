"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { getLocale, getTranslations } from "next-intl/server";
import { searchDestinations, type DestinationOption } from "@/lib/places/destinations";
import { createClient } from "@/lib/supabase/server";
import { daysBetween, parseTripForm, type TripFormState } from "@/lib/trip-form";
import { findTrip } from "@/lib/trip";

/** Destination suggestions for the trip form. Signed-in users only. */
export async function findDestinations(query: string): Promise<DestinationOption[]> {
  const q = query.trim();
  if (q.length < 2 || q.length > 80) return [];
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims) return [];
  try {
    return await searchDestinations(q, await getLocale());
  } catch (err) {
    console.error("destination search failed", { error: (err as Error).message });
    return [];
  }
}

/** Invites each email to the trip. A failed invite is logged and skipped: the trip is already saved. */
async function invite(supabase: Awaited<ReturnType<typeof createClient>>, tripId: string, emails: string[]) {
  for (const email of emails) {
    const { error } = await supabase.rpc("invite_to_trip", { p_trip: tripId, p_email: email });
    if (error) console.error("invite failed", { tripId, error: error.message });
  }
}

/** Creates the trip (the caller becomes its first member) and invites the companions by email. */
export async function createTrip(_prev: TripFormState, formData: FormData): Promise<TripFormState> {
  const t = await getTranslations("setup");
  const fields = parseTripForm(formData, t, await getLocale());
  if (typeof fields === "string") return { message: fields };
  const { name, start, end, partners, destination: d } = fields;

  const supabase = await createClient();
  const { data: tripId, error } = await supabase.rpc("create_trip", {
    p_name: name,
    p_start: start,
    p_end: end,
    p_destination: d.destination,
    p_country_code: d.countryCode,
    p_lat: d.lat,
    p_lng: d.lng,
    p_bbox: d.bbox,
    p_timezone: d.timezone,
    p_local_currency: d.localCurrency,
    p_home_currency: d.homeCurrency,
    p_stops: d.stops,
  });
  if (error || !tripId) {
    console.error("create_trip failed", { error: error?.message });
    if (error?.message.includes("name not allowed")) return { message: (await getTranslations("common"))("nameNotAllowed") };
    return { message: t("createFailed") };
  }

  await invite(supabase, tripId, partners);
  redirect(`/t/${tripId}`);
}

/**
 * Saves a trip's setup fields. With "shiftPlan" ticked, the day plan moves by as many days as the
 * start date did (counted here from the stored trip, not from the browser). Items still outside the
 * new dates are moved to the first or last day by update_trip, so none go missing.
 */
export async function updateTrip(tripId: string, _prev: TripFormState, formData: FormData): Promise<TripFormState> {
  const t = await getTranslations("setup");
  const trip = await findTrip(tripId);
  if (!trip) return { message: t("notFound") };
  const fields = parseTripForm(formData, t, await getLocale());
  if (typeof fields === "string") return { message: fields };
  const { name, start, end, partners, destination: d } = fields;
  const shift = formData.get("shiftPlan") === "on" ? daysBetween(trip.start_date, start) : 0;

  const supabase = await createClient();
  const { error } = await supabase.rpc("update_trip", {
    p_trip: trip.id,
    p_name: name,
    p_start: start,
    p_end: end,
    p_destination: d.destination,
    p_country_code: d.countryCode,
    p_lat: d.lat,
    p_lng: d.lng,
    p_bbox: d.bbox,
    p_timezone: d.timezone,
    p_local_currency: d.localCurrency,
    p_home_currency: d.homeCurrency,
    p_shift_days: shift,
    p_stops: d.stops,
  });
  if (error) {
    console.error("update_trip failed", { tripId, error: error.message });
    if (error.message.includes("home currency")) {
      return { message: t("homeCurrencyUsed") };
    }
    if (error.message.includes("name not allowed")) return { message: (await getTranslations("common"))("nameNotAllowed") };
    return { message: t("saveFailed") };
  }

  await invite(supabase, trip.id, partners);
  revalidatePath("/t/[tripId]", "layout");
  redirect(`/t/${trip.id}`);
}
