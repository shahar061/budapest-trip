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

/** Input for adding a place to the pool by hand. */
export const newPlaceSchema = z.object({
  name: z.string().trim().min(1).max(200),
  category: placeCategorySchema,
  address: z.string().trim().max(300).optional(),
  lat: z.number().min(-90).max(90).optional(),
  lng: z.number().min(-180).max(180).optional(),
  url: z.url().optional(),
  notes: z.string().max(2000).optional(),
});
export type NewPlace = z.infer<typeof newPlaceSchema>;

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
