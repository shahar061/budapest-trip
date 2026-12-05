import { z } from "zod";

/** Place categories. Keys match the `place_category` enum in the database. */
export const PLACE_CATEGORIES = {
  food: "אוכל",
  baths: "מרחצאות",
  sight: "אתר",
  market: "שוק",
  shopping: "שופינג",
  nightlife: "לילה",
  other: "אחר",
} as const;
export type PlaceCategory = keyof typeof PLACE_CATEGORIES;
export const placeCategorySchema = z.enum(
  Object.keys(PLACE_CATEGORIES) as [PlaceCategory, ...PlaceCategory[]],
);

export const placeSourceSchema = z.enum(["manual", "video", "suggestion"]);
export type PlaceSource = z.infer<typeof placeSourceSchema>;

export const currencySchema = z.enum(["HUF", "EUR", "ILS"]);
export type Currency = z.infer<typeof currencySchema>;

export const itemKindSchema = z.enum(["place", "flight", "lodging", "transport", "note"]);
export type ItemKind = z.infer<typeof itemKindSchema>;

export const documentKindSchema = z.enum([
  "flight",
  "lodging",
  "insurance",
  "passport",
  "ticket",
  "other",
]);
export type DocumentKind = z.infer<typeof documentKindSchema>;

export const expenseCategorySchema = z.enum([
  "food",
  "attractions",
  "transport",
  "shopping",
  "lodging",
  "other",
]);
export type ExpenseCategory = z.infer<typeof expenseCategorySchema>;

/** Hebrew labels for place sources. */
export const PLACE_SOURCES = { manual: "ידני", video: "מסרטון", suggestion: "הצעה" } as const;

/** Input for adding a place to the pool by hand. */
export const newPlaceSchema = z.object({
  name: z.string().trim().min(1).max(200),
  category: placeCategorySchema,
  address: z.string().trim().max(300).optional(),
  lat: z.number().min(-90).max(90).optional(),
  lng: z.number().min(-180).max(180).optional(),
  url: z.url().optional(),
  openingHours: z.string().trim().max(300).optional(),
  price: z.string().trim().max(100).optional(),
  notes: z.string().max(2000).optional(),
});
export type NewPlace = z.infer<typeof newPlaceSchema>;

/** A row of `places` as the app reads it. `opening_hours` holds `{ text }` for hand-entered hours. */
export type Place = {
  id: string;
  trip_id: string;
  name: string;
  category: PlaceCategory;
  address: string | null;
  lat: number | null;
  lng: number | null;
  url: string | null;
  opening_hours: { text?: string } | null;
  price: string | null;
  notes: string | null;
  source: PlaceSource;
  created_at: string;
};

/** A row of `itinerary_items`. `sort_order` is a float so a move only rewrites the moved row. */
export type ItineraryItem = {
  id: string;
  trip_id: string;
  day: string;
  start_time: string | null;
  duration_minutes: number | null;
  sort_order: number;
  kind: ItemKind;
  place_id: string | null;
  title: string | null;
  notes: string | null;
  created_at: string;
};

export const ITEM_KINDS: Record<ItemKind, string> = {
  place: "מקום",
  flight: "טיסה",
  lodging: "לינה",
  transport: "תחבורה",
  note: "הערה",
};

/** A hand-entered schedule item that is not a place (note, flight, lodging, transport). */
export const newCustomItemSchema = z.object({
  kind: z.enum(["note", "flight", "lodging", "transport"]),
  title: z.string().trim().min(1).max(200),
  startTime: z.string().regex(/^\d{2}:\d{2}$/).optional(),
  durationMinutes: z.number().int().positive().max(24 * 60).optional(),
  notes: z.string().max(2000).optional(),
});
export type NewCustomItem = z.infer<typeof newCustomItemSchema>;

/** One colour per trip day, in order. Day 7+ wraps around. */
export const DAY_COLORS = ["#33479E", "#0E7C74", "#B4441C", "#8E2A73", "#7A5A00", "#5B3FA0"] as const;
export function dayColor(index: number): string {
  return DAY_COLORS[((index % DAY_COLORS.length) + DAY_COLORS.length) % DAY_COLORS.length];
}

/** A sort_order value between two neighbours (either may be missing at the ends of a list). */
export function sortOrderBetween(before: number | undefined, after: number | undefined): number {
  if (before === undefined && after === undefined) return 1000;
  if (before === undefined) return after! - 1000;
  if (after === undefined) return before + 1000;
  return (before + after) / 2;
}

/** What the LLM must return for an imported TikTok/Reels video. */
export const videoExtractionSchema = z.object({
  language: z.string(),
  transcript: z.string(),
  summary: z.string(),
  places: z.array(
    z.object({
      name: z.string(),
      category: placeCategorySchema,
      quote: z.string(),
      area_hint: z.string().optional(),
    }),
  ),
  tips: z.array(z.string()),
});
export type VideoExtraction = z.infer<typeof videoExtractionSchema>;
