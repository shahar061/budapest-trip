import { Suspense } from "react";
import { WithTripData } from "../with-trip-data";
import { PoolScreen } from "./pool-screen";

export default function Page() {
  return (
    <Suspense fallback={<div className="h-16 border-b border-line bg-surface" aria-hidden="true" />}>
      <WithTripData>
        <PoolScreen />
      </WithTripData>
    </Suspense>
  );
}
