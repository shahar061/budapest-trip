"use client";

import { useParams } from "next/navigation";
import { tripPath } from "./trip-path";

/** The trip id of the /t/[tripId] page being shown, or null outside a trip. */
export function useTripId(): string | null {
  const { tripId } = useParams<{ tripId?: string }>() ?? {};
  return typeof tripId === "string" ? tripId : null;
}

/** Builds links inside the current trip: `href("/pool")` → `/t/<id>/pool`. */
export function useTripHref(): (section?: string) => string {
  const tripId = useTripId();
  return (section = "") => (tripId ? tripPath(tripId, section) : section || "/");
}
