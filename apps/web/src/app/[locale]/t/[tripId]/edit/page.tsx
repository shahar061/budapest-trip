import { useTranslations } from "next-intl";
import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import Link from "next/link";
import { Suspense } from "react";
import { updateTrip } from "@/app/[locale]/setup/actions";
import { TripForm } from "@/components/trip-form";
import { createClient } from "@/lib/supabase/server";
import { findTrip, getTrip, isTripCreator, tripStops } from "@/lib/trip";
import { tripPath } from "@/lib/trip-path";
import { TripDangerZone } from "./trip-danger-zone";

export async function generateMetadata({ params }: PageProps<"/[locale]/t/[tripId]/edit">): Promise<Metadata> {
  const trip = await findTrip((await params).tripId);
  const t = await getTranslations("editTrip");
  return { title: trip ? t("docTitle", { name: trip.name }) : t("docTitleBare") };
}

/** The setup form again, filled in, for changing a trip after it was created. */
export default function EditTripPage({ params }: PageProps<"/[locale]/t/[tripId]/edit">) {
  const tc = useTranslations("common");
  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
      <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
        <Suspense fallback={<p className="text-center text-muted">{tc("loading")}</p>}>
          <EditTrip params={params} />
        </Suspense>
      </main>
    </div>
  );
}

async function EditTrip({ params }: { params: Promise<{ tripId: string }> }) {
  const trip = await getTrip((await params).tripId);
  const [t, tCommon] = [await getTranslations("editTrip"), await getTranslations("common")];
  const supabase = await createClient();
  const [items, expenses, isCreator] = await Promise.all([
    supabase.from("itinerary_items").select("day").eq("trip_id", trip.id),
    supabase.from("expenses").select("id", { count: "exact", head: true }).eq("trip_id", trip.id),
    isTripCreator(trip.id),
  ]);
  if (items.error) console.error("load itinerary days failed", { tripId: trip.id, error: items.error.message });
  if (expenses.error) console.error("count expenses failed", { tripId: trip.id, error: expenses.error.message });

  return (
    <>
      <div className="flex flex-col gap-1">
        <div className="flex items-center justify-between gap-3">
          <h1 className="font-display text-3xl font-bold">{t("title")}</h1>
          <Link href={tripPath(trip.id)} className="text-sm text-muted hover:text-accent">{tCommon("cancel")}</Link>
        </div>
        <p className="text-muted">{t("hint")}</p>
      </div>
      <TripForm
        action={updateTrip.bind(null, trip.id)}
        initial={{
          name: trip.name,
          start: trip.start_date,
          end: trip.end_date,
          homeCurrency: trip.home_currency,
          stops: tripStops(trip),
          timezone: trip.timezone,
          localCurrency: trip.local_currency,
        }}
        planDays={(items.data ?? []).map((i) => i.day as string)}
        // On a failed count, lock anyway: the database refuses the change when there are expenses.
        homeCurrencyLocked={!!expenses.error || (expenses.count ?? 0) > 0}
      />
      <TripDangerZone tripId={trip.id} tripName={trip.name} isCreator={isCreator} />
    </>
  );
}
