import { Suspense } from "react";
import { WithTripData } from "../with-trip-data";
import { PoolScreen } from "./pool-screen";

export default function Page({ params }: PageProps<"/[locale]/t/[tripId]/pool">) {
  return (
    <Suspense fallback={<div className="h-16 border-b border-line bg-surface" aria-hidden="true" />}>
      <WithTripData params={params}>
        <PoolScreen />
      </WithTripData>
    </Suspense>
  );
}
