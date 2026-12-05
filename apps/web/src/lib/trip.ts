import { createClient } from "@/lib/supabase/server";

export type Trip = {
  id: string;
  name: string;
  start_date: string;
  end_date: string;
};

/** The signed-in user's trip (the most recent one they belong to), or null. */
export async function getCurrentTrip(): Promise<Trip | null> {
  const supabase = await createClient();
  const { data } = await supabase
    .from("trips")
    .select("id, name, start_date, end_date")
    .order("start_date", { ascending: false })
    .limit(1)
    .maybeSingle();
  return data;
}

/** Every date from start to end inclusive, as YYYY-MM-DD. */
export function tripDays(trip: Pick<Trip, "start_date" | "end_date">): string[] {
  const days: string[] = [];
  const d = new Date(`${trip.start_date}T00:00:00Z`);
  const end = new Date(`${trip.end_date}T00:00:00Z`);
  while (d <= end) {
    days.push(d.toISOString().slice(0, 10));
    d.setUTCDate(d.getUTCDate() + 1);
  }
  return days;
}

const WEEKDAY = ["א׳", "ב׳", "ג׳", "ד׳", "ה׳", "ו׳", "ש׳"];

export function dayLabel(iso: string): { weekday: string; day: string; full: string } {
  const d = new Date(`${iso}T00:00:00Z`);
  const day = String(d.getUTCDate());
  const month = String(d.getUTCMonth() + 1);
  return { weekday: WEEKDAY[d.getUTCDay()], day, full: `${day}.${month}` };
}
