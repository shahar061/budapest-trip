import { Suspense } from "react";
import { WithTripData } from "../with-trip-data";
import { TimelineScreen } from "./timeline-screen";

export default function TimelinePage() {
  return (
    <Suspense fallback={<div className="h-16 border-b border-line bg-surface" aria-hidden="true" />}>
      <WithTripData>
        <TimelineScreen />
      </WithTripData>
    </Suspense>
  );
}
