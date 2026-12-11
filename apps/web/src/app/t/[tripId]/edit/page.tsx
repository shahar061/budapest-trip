import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";
import { updateTrip } from "@/app/setup/actions";
import { TripForm } from "@/components/trip-form";
import { createClient } from "@/lib/supabase/server";
import { findTrip, getTrip } from "@/lib/trip";
import { tripPath } from "@/lib/trip-path";

export async function generateMetadata({ params }: PageProps<"/t/[tripId]/edit">): Promise<Metadata> {
  const trip = await findTrip((await params).tripId);
  return { title: trip ? `עריכת ${trip.name}` : "עריכת טיול" };
}

/** The setup form again, filled in, for changing a trip after it was created. */
export default function EditTripPage({ params }: PageProps<"/t/[tripId]/edit">) {
  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
      <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
        <Suspense fallback={<p className="text-center text-muted">טוען…</p>}>
          <EditTrip params={params} />
        </Suspense>
      </main>
    </div>
  );
}

async function EditTrip({ params }: { params: Promise<{ tripId: string }> }) {
  const trip = await getTrip((await params).tripId);
  const supabase = await createClient();
  const [items, expenses] = await Promise.all([
    supabase.from("itinerary_items").select("day").eq("trip_id", trip.id),
    supabase.from("expenses").select("id", { count: "exact", head: true }).eq("trip_id", trip.id),
  ]);
  if (items.error) console.error("load itinerary days failed", { tripId: trip.id, error: items.error.message });
  if (expenses.error) console.error("count expenses failed", { tripId: trip.id, error: expenses.error.message });

  return (
    <>
      <div className="flex flex-col gap-1">
        <div className="flex items-center justify-between gap-3">
          <h1 className="font-display text-3xl font-bold">עריכת הטיול</h1>
          <Link href={tripPath(trip.id)} className="text-sm text-muted hover:text-teal">ביטול</Link>
        </div>
        <p className="text-muted">אפשר לשנות כל פרט. השינוי נשמר לכל מי שבטיול.</p>
      </div>
      <TripForm
        action={updateTrip.bind(null, trip.id)}
        initial={{
          name: trip.name,
          start: trip.start_date,
          end: trip.end_date,
          homeCurrency: trip.home_currency,
          destination: {
            label: trip.destination,
            destination: trip.destination,
            countryCode: trip.country_code ?? "",
            lat: trip.lat,
            lng: trip.lng,
            bbox: trip.bbox?.length === 4 ? (trip.bbox as [number, number, number, number]) : null,
            timezone: trip.timezone,
            localCurrency: trip.local_currency,
          },
        }}
        planDays={(items.data ?? []).map((i) => i.day as string)}
        // On a failed count, lock anyway: the database refuses the change when there are expenses.
        homeCurrencyLocked={!!expenses.error || (expenses.count ?? 0) > 0}
      />
    </>
  );
}
