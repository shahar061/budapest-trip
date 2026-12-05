import { redirect } from "next/navigation";
import { getCurrentTrip, getTripData, tripDays, tripDestination } from "@/lib/trip";
import { TripDataProvider } from "@/lib/trip-data";

/** Loads the signed-in user's trip and hands it to the client store. Render inside <Suspense>: it reads cookies. */
export async function WithTripData({ children }: { children: React.ReactNode }) {
  const trip = await getCurrentTrip();
  if (!trip) redirect("/setup");
  const { places, items } = await getTripData(trip.id);
  return (
    <TripDataProvider tripId={trip.id} tripName={trip.name} destination={tripDestination(trip)} days={tripDays(trip)} initialPlaces={places} initialItems={items}>
      {children}
    </TripDataProvider>
  );
}
