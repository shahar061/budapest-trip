import Link from "next/link";
import { Suspense } from "react";
import { redirect } from "next/navigation";
import { tripDateRange } from "@/lib/days";
import { listTrips } from "@/lib/trip";
import { tripPath } from "@/lib/trip-path";

/** The user's trips. With one trip it goes straight there, with none to /setup (src/proxy.ts usually does this first). */
export default function HomePage() {
  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col justify-center gap-6 px-4 py-10">
      <h1 className="font-display text-3xl font-bold">הטיולים שלי</h1>
      <Suspense fallback={<p className="text-muted">טוען…</p>}>
        <TripList />
      </Suspense>
      <Link href="/setup" className="btn btn-primary h-12">
        + טיול חדש
      </Link>
    </main>
  );
}

async function TripList() {
  const trips = await listTrips();
  if (trips.length === 0) redirect("/setup");
  if (trips.length === 1) redirect(tripPath(trips[0].id));
  return (
    <ul className="flex flex-col gap-3">
      {trips.map((t) => (
        <li key={t.id}>
          <Link href={tripPath(t.id)}
            className="flex flex-col gap-0.5 rounded-2xl border border-line bg-surface px-4 py-3 shadow-card transition hover:-translate-y-0.5 hover:border-teal hover:shadow-float">
            <span className="font-display text-lg font-bold">{t.name}</span>
            <span className="text-sm text-muted tabular-nums">{t.destination} · {tripDateRange(t.start_date, t.end_date)}</span>
          </Link>
        </li>
      ))}
    </ul>
  );
}
