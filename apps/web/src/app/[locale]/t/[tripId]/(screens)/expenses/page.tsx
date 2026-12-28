import { Suspense } from "react";
import { getTrip, getExpensesData } from "@/lib/trip";
import { ExpensesProvider } from "@/lib/expenses/store";
import { WithTripData, type TripParams } from "../with-trip-data";
import { ExpensesScreen } from "./expenses-screen";

export default function Page({ params }: PageProps<"/[locale]/t/[tripId]/expenses">) {
  return (
    <Suspense fallback={<div className="h-14 border-b border-line bg-surface md:hidden" aria-hidden="true" />}>
      <WithTripData params={params}>
        <WithExpenses params={params}>
          <ExpensesScreen />
        </WithExpenses>
      </WithTripData>
    </Suspense>
  );
}

/** Loads the trip's expenses and members for the client store. Reads cookies, so it renders inside the Suspense above. */
async function WithExpenses({ params, children }: { params: TripParams; children: React.ReactNode }) {
  const trip = await getTrip((await params).tripId);
  const { expenses, members, me } = await getExpensesData(trip.id);
  return (
    <ExpensesProvider tripId={trip.id} initialExpenses={expenses} members={members} me={me}>
      {children}
    </ExpensesProvider>
  );
}
