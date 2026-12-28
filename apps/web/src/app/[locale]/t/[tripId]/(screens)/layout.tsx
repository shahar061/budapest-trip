import type { Metadata } from "next";
import { Suspense } from "react";
import { tripDateRange } from "@/lib/days";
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
    <div className="flex min-h-dvh flex-col">
      <Suspense fallback={<TopBarShell />}><TripTopBar params={params} /></Suspense>
      <div className="flex min-w-0 flex-1 flex-col pb-[calc(68px+env(safe-area-inset-bottom))] md:pb-0">{children}</div>
      <Suspense fallback={<TabBarShell />}><TabBar /></Suspense>
      <OfflineIndicator />
      <Suspense fallback={null}><ServiceWorker /></Suspense>
    </div>
  );
}

async function TripTopBar({ params }: { params: Promise<{ tripId: string }> }) {
  const trip = await findTrip((await params).tripId);
  if (!trip) return <TopBarShell />;
  return <TopBar name={trip.name} dates={tripDateRange(trip.start_date, trip.end_date)} people={await getTravelerNames(trip.id)} />;
}
