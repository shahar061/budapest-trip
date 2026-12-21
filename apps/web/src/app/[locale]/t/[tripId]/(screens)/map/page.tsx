import { Suspense } from "react";
import { WithTripData } from "../with-trip-data";
import { MapScreen } from "./map-screen";

export default function Page({ params }: PageProps<"/[locale]/t/[tripId]/map">) {
  return (
    <Suspense fallback={<div className="flex-1 animate-pulse bg-[#E8EDF2]" />}>
      <WithTripData params={params}>
        <MapScreen />
      </WithTripData>
    </Suspense>
  );
}
