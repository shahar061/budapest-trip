import { Suspense } from "react";
import { WithTripData } from "../with-trip-data";
import { TimelineScreen } from "./timeline-screen";

export default function TimelinePage({ params }: PageProps<"/[locale]/t/[tripId]/timeline">) {
  return (
    <Suspense fallback={<div className="h-16 border-b border-line bg-surface md:hidden" aria-hidden="true" />}>
      <WithTripData params={params}>
        <TimelineScreen />
      </WithTripData>
    </Suspense>
  );
}
