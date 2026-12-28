import Link from "next/link";
import { Suspense } from "react";
import { getTranslations } from "next-intl/server";
import { redirect } from "next/navigation";
import { tripDateRange } from "@/lib/days";
import { RecentlyDeletedLink } from "@/components/recently-deleted-link";
import { Invitations } from "@/components/invitations";
import { listInvitations } from "@/lib/invitations";
import { listTrips } from "@/lib/trip";
import { tripPath } from "@/lib/trip-path";

/**
 * The user's trips, under any invitations waiting for an answer. With no invitation, one trip opens
 * right away and none goes to /setup (src/proxy.ts usually does this first).
 */
export default async function HomePage() {
  const t = await getTranslations();
  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col justify-center gap-6 px-4 py-10">
      <h1 className="font-display text-3xl font-bold">{t("home.title")}</h1>
      <Suspense fallback={null}>
        <Invitations />
      </Suspense>
      <Suspense fallback={<p className="text-muted">{t("app.loading")}</p>}>
        <TripList />
      </Suspense>
      <Link href="/setup" className="btn btn-primary h-12">
        {t("home.newTrip")}
      </Link>
      <Link href="/settings" className="btn btn-outline h-11">
        {t("home.settings")}
      </Link>
      <Suspense fallback={null}>
        <RecentlyDeletedLink />
      </Suspense>
    </main>
  );
}

async function TripList() {
  const [trips, invitations] = await Promise.all([listTrips(), listInvitations()]);
  if (invitations.length === 0) {
    if (trips.length === 0) redirect("/setup");
    if (trips.length === 1) redirect(tripPath(trips[0].id));
  }
  if (trips.length === 0) return null;
  return (
    <ul className="flex flex-col gap-3">
      {trips.map((t) => (
        <li key={t.id}>
          <Link href={tripPath(t.id)}
            className="flex flex-col gap-0.5 rounded-2xl border border-line bg-surface px-4 py-3 shadow-card transition hover:-translate-y-0.5 hover:border-accent hover:shadow-float">
            <span className="font-display text-lg font-bold">{t.name}</span>
            <span className="text-sm text-muted tabular-nums">{t.destination} · {tripDateRange(t.start_date, t.end_date)}</span>
          </Link>
        </li>
      ))}
    </ul>
  );
}

