import { getTrip, getTripData, tripDays, tripDestination } from "@/lib/trip";
import { TripDataProvider } from "@/lib/trip-data";

export type TripParams = Promise<{ tripId: string }>;

/** Loads the trip in the URL and hands it to the client store. Render inside <Suspense>: it reads cookies. */
export async function WithTripData({ params, children }: { params: TripParams; children: React.ReactNode }) {
  const trip = await getTrip((await params).tripId);
  const { places, items } = await getTripData(trip.id);
  return (
    <TripDataProvider tripId={trip.id} tripName={trip.name} destination={tripDestination(trip)} days={tripDays(trip)} initialPlaces={places} initialItems={items}>
      {children}
    </TripDataProvider>
  );
}
