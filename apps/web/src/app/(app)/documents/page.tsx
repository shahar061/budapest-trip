import { Suspense } from "react";
import { redirect } from "next/navigation";
import { getCurrentTrip, getDocuments } from "@/lib/trip";
import { DocumentsProvider } from "@/lib/documents/store";
import { WithTripData } from "../with-trip-data";
import { DocsWallet } from "./docs-wallet";

export default function Page() {
  return (
    <Suspense fallback={<div className="h-14 border-b border-line bg-surface" aria-hidden="true" />}>
      <WithTripData>
        <WithDocuments>
          <DocsWallet />
        </WithDocuments>
      </WithTripData>
    </Suspense>
  );
}

/** Loads the trip's documents for the client store. Reads cookies, so it renders inside the Suspense above. */
async function WithDocuments({ children }: { children: React.ReactNode }) {
  const trip = await getCurrentTrip();
  if (!trip) redirect("/setup");
  const docs = await getDocuments(trip.id);
  return <DocumentsProvider tripId={trip.id} initialDocs={docs}>{children}</DocumentsProvider>;
}
