import { Suspense } from "react";
import { WithVideos } from "../videos/with-videos";
import { WithTripData } from "../with-trip-data";
import { ImportsPanel } from "./imports-panel";
import { PoolScreen } from "./pool-screen";

export default function Page({ params }: PageProps<"/[locale]/t/[tripId]/pool">) {
  return (
    <Suspense fallback={<div className="h-16 border-b border-line bg-surface md:hidden" aria-hidden="true" />}>
      <WithTripData params={params}>
        {/* The panel streams in on its own, so the places never wait for the imports. */}
        <PoolScreen imports={
          <Suspense fallback={null}>
            <WithVideos params={params}><ImportsPanel /></WithVideos>
          </Suspense>
        } />
      </WithTripData>
    </Suspense>
  );
}
