import { Suspense } from "react";
import { TripForm } from "@/components/trip-form";
import { RecentlyDeletedLink } from "@/components/recently-deleted-link";
import { createTrip } from "./actions";

export default function SetupPage() {
  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
      <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
        <div className="flex flex-col gap-1">
          <h1 className="font-display text-3xl font-bold">יוצרים טיול</h1>
          <p className="text-muted">לאן נוסעים ומתי. אפשר לשנות אחר כך.</p>
        </div>
        <TripForm action={createTrip} />
        {/* With every trip deleted, "/" lands here, so restoring has to be reachable from here too. */}
        <Suspense fallback={null}>
          <RecentlyDeletedLink />
        </Suspense>
      </main>
    </div>
  );
}
