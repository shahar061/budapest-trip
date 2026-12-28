import { Suspense } from "react";
import { WithTripData } from "./with-trip-data";
import { ScheduleScreen } from "./_schedule/schedule-screen";

export default function SchedulePage({ params }: PageProps<"/[locale]/t/[tripId]">) {
  return (
    <Suspense fallback={<HeaderSkeleton />}>
      <WithTripData params={params}>
        <ScheduleScreen />
      </WithTripData>
    </Suspense>
  );
}

function HeaderSkeleton() {
  return <div className="h-16 border-b border-line bg-surface md:hidden" aria-hidden="true" />;
}
