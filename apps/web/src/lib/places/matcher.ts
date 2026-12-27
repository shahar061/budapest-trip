import type { PlaceCategory } from "@trip/core";

/** A place name the model heard in a video, to look up on a real map. */
export type MatchQuery = { name: string; areaHint?: string; category: PlaceCategory };

/** A real map entry. Coordinates always come from here, never from the model. */
export type PlaceMatch = {
  name: string;
  address: string | null;
  lat: number;
  lng: number;
  /** Provider-prefixed id, e.g. "here:here:pds:place:…" or later "google:ChIJ…". */
  ref: string;
};

/** Swap in a Google Places matcher later by implementing this. */
export interface PlaceMatcher {
  match(query: MatchQuery): Promise<PlaceMatch | null>;
}
