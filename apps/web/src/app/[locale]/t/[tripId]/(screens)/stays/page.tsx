import { Suspense } from "react";
import { getDocuments, getExpensesData, getTrip } from "@/lib/trip";
import { DocumentsProvider } from "@/lib/documents/store";
import { ExpensesProvider } from "@/lib/expenses/store";
import { WithTripData, type TripParams } from "../with-trip-data";
import { BookingsScreen } from "./bookings-screen";

export default function Page({ params }: PageProps<"/[locale]/t/[tripId]/stays">) {
  return (
    <Suspense fallback={<div className="h-14 border-b border-line bg-surface md:hidden" aria-hidden="true" />}>
      <WithTripData params={params}>
        <WithLinked params={params}>
          <BookingsScreen />
        </WithLinked>
      </WithTripData>
    </Suspense>
  );
}

/** A hotel's price becomes an expense and its voucher a document, so this screen needs both stores. */
async function WithLinked({ params, children }: { params: TripParams; children: React.ReactNode }) {
  const trip = await getTrip((await params).tripId);
  const [{ expenses, members, me }, docs] = await Promise.all([getExpensesData(trip.id), getDocuments(trip.id)]);
  return (
    <ExpensesProvider tripId={trip.id} initialExpenses={expenses} members={members} me={me}>
      <DocumentsProvider tripId={trip.id} initialDocs={docs}>{children}</DocumentsProvider>
    </ExpensesProvider>
  );
}
