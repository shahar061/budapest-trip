/** Where a trip screen lives. `section` is "" for the schedule, or "/pool", "/expenses", … */
export const tripPath = (tripId: string, section = "") => `/t/${tripId}${section}`;
