import type { Metadata } from "next";
import Link from "next/link";
import { Suspense } from "react";
import { getTranslations } from "next-intl/server";
import { tripDateRange } from "@/lib/days";
import { listDeletedTrips } from "@/lib/trip";
import { RestoreButton } from "./restore-button";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("trash"))("title") };
}

const DAY_MS = 24 * 60 * 60 * 1000;

/** "Recently deleted": the user's deleted trips, each restorable until the daily cleanup removes it. */
export default async function TrashPage({ searchParams }: PageProps<"/[locale]/trash">) {
  const t = await getTranslations("trash");
  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col gap-5 px-4 py-10">
      <div className="flex items-center justify-between gap-3">
        <h1 className="font-display text-3xl font-bold">{t("title")}</h1>
        <Link href="/" className="text-sm text-muted hover:text-accent">{t("back")}</Link>
      </div>
      <Suspense fallback={<p className="text-muted">…</p>}>
        <DeletedList searchParams={searchParams} />
      </Suspense>
    </main>
  );
}

async function DeletedList({ searchParams }: { searchParams: PageProps<"/[locale]/trash">["searchParams"] }) {
  const t = await getTranslations("trash");
  const [trips, params] = await Promise.all([listDeletedTrips(), searchParams]);
  const justDeleted = trips.find((trip) => trip.id === params.deleted);
  // Read once per request: how many whole days are left before each trip's cleanup.
  // eslint-disable-next-line react-hooks/purity
  const now = Date.now();
  return (
    <>
      {justDeleted && (
        <p role="status" className="rounded-2xl bg-ink px-4 py-3 text-sm text-white">
          {t("justDeleted", { name: justDeleted.name })}
        </p>
      )}
      <p className="text-sm text-muted">{t("intro")}</p>
      {trips.length === 0 ? (
        <p className="rounded-2xl border border-dashed border-line px-4 py-8 text-center text-muted">{t("empty")}</p>
      ) : (
        <ul className="flex flex-col gap-3">
          {trips.map((trip) => {
            const daysAgo = Math.max(0, Math.floor((now - Date.parse(trip.deleted_at)) / DAY_MS));
            const daysLeft = Math.max(1, Math.ceil((Date.parse(trip.purge_at) - now) / DAY_MS));
            return (
              <li key={trip.id} className="flex items-center gap-3 rounded-2xl border border-line bg-surface px-4 py-3 shadow-card">
                <div className="flex min-w-0 flex-1 flex-col gap-0.5">
                  <span className="font-display text-lg font-bold">{trip.name}</span>
                  <span className="text-sm text-muted tabular-nums">{trip.destination} · {tripDateRange(trip.start_date, trip.end_date)}</span>
                  <span className={`text-xs font-semibold ${daysLeft <= 5 ? "text-[#a33a17]" : "text-muted"}`}>
                    {t("deletedAgo", { days: daysAgo })} · {t("daysLeft", { days: daysLeft })}
                  </span>
                </div>
                <RestoreButton tripId={trip.id} tripName={trip.name} />
              </li>
            );
          })}
        </ul>
      )}
      <p className="text-xs text-muted">{t("creatorOnly")}</p>
    </>
  );
}
