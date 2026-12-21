import type { Metadata } from "next";
import { Suspense } from "react";
import { findTrip } from "@/lib/trip";
import { OfflineIndicator, ServiceWorker } from "@/components/pwa";
import { NavRail, NavRailShell, TabBar, TabBarShell } from "./nav";

/** Tab title "<trip name> · הטיולים שלנו" on every trip screen; findTrip is per-request cached. */
export async function generateMetadata({ params }: LayoutProps<"/[locale]/t/[tripId]">): Promise<Metadata> {
  const trip = await findTrip((await params).tripId);
  return trip ? { title: trip.name } : {};
}

// The nav and the service worker read the trip id from the URL, so they stream in after the static shell.
export default function AppLayout({ children }: LayoutProps<"/[locale]/t/[tripId]">) {
  return (
    <div className="flex min-h-dvh">
      <Suspense fallback={<NavRailShell />}><NavRail /></Suspense>
      <div className="flex min-w-0 flex-1 flex-col pb-[calc(68px+env(safe-area-inset-bottom))] md:pb-0">{children}</div>
      <Suspense fallback={<TabBarShell />}><TabBar /></Suspense>
      <OfflineIndicator />
      <Suspense fallback={null}><ServiceWorker /></Suspense>
    </div>
  );
}
