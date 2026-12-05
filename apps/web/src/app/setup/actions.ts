"use server";

import { redirect } from "next/navigation";
import { RATE_CURRENCIES, tripDestinationSchema } from "@trip/core";
import { searchDestinations, type DestinationOption } from "@/lib/places/destinations";
import { createClient } from "@/lib/supabase/server";

export type SetupState = { message?: string };

/** Destination suggestions for the setup form. Signed-in users only. */
export async function findDestinations(query: string): Promise<DestinationOption[]> {
  const q = query.trim();
  if (q.length < 2 || q.length > 80) return [];
  const supabase = await createClient();
  const { data } = await supabase.auth.getClaims();
  if (!data?.claims) return [];
  try {
    return await searchDestinations(q);
  } catch (err) {
    console.error("destination search failed", { error: (err as Error).message });
    return [];
  }
}

function isTimeZone(tz: string): boolean {
  try {
    new Intl.DateTimeFormat("en", { timeZone: tz });
    return true;
  } catch {
    return false;
  }
}

/** Creates the trip (the caller becomes its first member) and invites the companion by email. */
export async function createTrip(_prev: SetupState, formData: FormData): Promise<SetupState> {
  const name = String(formData.get("name") ?? "").trim();
  const start = String(formData.get("start") ?? "");
  const end = String(formData.get("end") ?? "");
  const partner = String(formData.get("partner") ?? "").trim().toLowerCase();

  if (!name || !start || !end) return { message: "צריך שם ותאריכים." };
  if (end < start) return { message: "תאריך החזרה לפני תאריך היציאה." };

  let picked: unknown = null;
  try {
    picked = JSON.parse(String(formData.get("place") ?? "null"));
  } catch {
    picked = null;
  }
  const parsed = tripDestinationSchema.safeParse({
    ...(picked && typeof picked === "object" ? picked : {}),
    timezone: String(formData.get("timezone") ?? ""),
    localCurrency: String(formData.get("localCurrency") ?? "").trim().toUpperCase(),
    homeCurrency: String(formData.get("homeCurrency") ?? "").trim().toUpperCase(),
  });
  if (!picked || !parsed.success) {
    return { message: picked ? "בדקו את אזור הזמן והמטבעות (קוד בן 3 אותיות, למשל EUR)." : "בחרו יעד מהרשימה." };
  }
  const d = parsed.data;
  if (!isTimeZone(d.timezone)) return { message: "אזור הזמן לא מוכר." };
  if (!RATE_CURRENCIES.includes(d.homeCurrency)) {
    return { message: `אין שערי המרה ל-${d.homeCurrency}. בחרו מטבע בית אחר (למשל ILS, EUR, USD).` };
  }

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
  });
  if (error || !tripId) {
    console.error("create_trip failed", { error: error?.message });
    return { message: "לא הצלחנו ליצור את הטיול. נסו שוב." };
  }

  if (partner) {
    const { error: inviteError } = await supabase.rpc("invite_to_trip", { p_trip: tripId, p_email: partner });
    if (inviteError) console.error("invite failed", { tripId, error: inviteError.message });
  }
  redirect(`/t/${tripId}`);
}
