-- A cover photo for the trip's header in the mobile app: an Unsplash photo of the first destination,
-- picked once by /api/trips/[tripId]/cover and kept here, so the photo search runs once per trip
-- (and again only when someone asks for another photo). Members already may update their trip.
-- Shape: { id, url, color, author, authorUrl, link } (url is Unsplash's hotlinked image URL).
alter table trips add column cover_photo jsonb;
