import type { Metadata } from "next";
import { Suspense } from "react";
import { hasLocale } from "next-intl";
import { LOCALES } from "@/i18n/locales";
import { longDateRange } from "@/lib/days";
import { findTrip, getTravelerNames } from "@/lib/trip";
import { OfflineIndicator, ServiceWorker } from "@/components/pwa";
import { TabBar, TabBarShell, TopBar, TopBarShell } from "./nav";

/** Tab title "<trip name> · Tripalm" on every trip screen; findTrip is per-request cached. */
export async function generateMetadata({ params }: LayoutProps<"/[locale]/t/[tripId]">): Promise<Metadata> {
  const trip = await findTrip((await params).tripId);
  return trip ? { title: trip.name } : {};
}

// The nav and the service worker read the trip id from the URL, so they stream in after the static shell.
export default function AppLayout({ children, params }: LayoutProps<"/[locale]/t/[tripId]">) {
  return (
    <div className="flex min-h-dvh flex-col md:bg-surface">
      <Suspense fallback={<TopBarShell />}><TripTopBar params={params} /></Suspense>
      <div className="flex min-w-0 flex-1 flex-col pb-[calc(68px+env(safe-area-inset-bottom))] md:pb-0">{children}</div>
      <Suspense fallback={<TabBarShell />}><TabBar /></Suspense>
      <OfflineIndicator />
      <Suspense fallback={null}><ServiceWorker /></Suspense>
    </div>
  );
}

async function TripTopBar({ params }: { params: Promise<{ tripId: string; locale: string }> }) {
  const { tripId, locale } = await params;
  const trip = await findTrip(tripId);
  if (!trip || !hasLocale(LOCALES, locale)) return <TopBarShell />;
  const people = await getTravelerNames(trip.id);
  return (
    <TopBar tripId={trip.id} name={trip.name} photo={trip.cover_photo} dates={longDateRange(trip.start_date, trip.end_date, locale)}
      people={people.length > 1 ? new Intl.ListFormat(locale).format(people) : null} />
  );
}
