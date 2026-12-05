import { Suspense } from "react";
import { redirect } from "next/navigation";
import { getCurrentTrip, getExpensesData } from "@/lib/trip";
import { ExpensesProvider } from "@/lib/expenses/store";
import { WithTripData } from "../with-trip-data";
import { ExpensesScreen } from "./expenses-screen";

export default function Page() {
  return (
    <Suspense fallback={<div className="h-14 border-b border-line bg-surface" aria-hidden="true" />}>
      <WithTripData>
        <WithExpenses>
          <ExpensesScreen />
        </WithExpenses>
      </WithTripData>
    </Suspense>
  );
}

/** Loads the trip's expenses and members for the client store. Reads cookies, so it renders inside the Suspense above. */
async function WithExpenses({ children }: { children: React.ReactNode }) {
  const trip = await getCurrentTrip();
  if (!trip) redirect("/setup");
  const { expenses, members, me } = await getExpensesData(trip.id);
  return (
    <ExpensesProvider tripId={trip.id} initialExpenses={expenses} members={members} me={me}>
      {children}
    </ExpensesProvider>
  );
}
