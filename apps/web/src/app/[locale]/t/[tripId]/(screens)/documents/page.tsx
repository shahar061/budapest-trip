import { Suspense } from "react";
import { getTrip, getDocuments } from "@/lib/trip";
import { DocumentsProvider } from "@/lib/documents/store";
import { WithTripData, type TripParams } from "../with-trip-data";
import { DocumentsScreen } from "./documents-screen";

export default function Page({ params }: PageProps<"/[locale]/t/[tripId]/documents">) {
  return (
    <Suspense fallback={<div className="h-14 border-b border-line bg-surface md:hidden" aria-hidden="true" />}>
      <WithTripData params={params}>
        <WithDocuments params={params}>
          <DocumentsScreen />
        </WithDocuments>
      </WithTripData>
    </Suspense>
  );
}

/** Loads the trip's documents for the client store. Reads cookies, so it renders inside the Suspense above. */
async function WithDocuments({ params, children }: { params: TripParams; children: React.ReactNode }) {
  const trip = await getTrip((await params).tripId);
  const docs = await getDocuments(trip.id);
  return <DocumentsProvider tripId={trip.id} initialDocs={docs}>{children}</DocumentsProvider>;
}
