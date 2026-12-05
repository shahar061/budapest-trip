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

/** What the LLM must return for an imported TikTok/Reels video. Coordinates never come from the model. */
export const videoExtractionSchema = z.object({
  /** Short Hebrew title for the import list. */
  title: z.string(),
  /** ISO 639-1 code of the spoken language. */
  language: z.string(),
  /** Transcript in the spoken language. */
  transcript: z.string(),
  /** Hebrew summary, 1-3 sentences. */
  summary: z.string(),
  places: z.array(
    z.object({
      /** The place's own name as locals write it (Latin script), so the map search can find it. */
      name: z.string(),
      category: placeCategorySchema,
      /** What the video says about it, in Hebrew. */
      quote: z.string(),
      /** Street, district or landmark mentioned near it, if any. */
      area_hint: z.string().optional(),
    }),
  ),
  /** Practical tips from the video, in Hebrew. */
  tips: z.array(z.string()),
});
export type VideoExtraction = z.infer<typeof videoExtractionSchema>;

/** JSON Schema of `videoExtractionSchema`, for the model's structured-output mode. */
export function videoExtractionJsonSchema(): Record<string, unknown> {
  return z.toJSONSchema(videoExtractionSchema, { target: "draft-7" }) as Record<string, unknown>;
}

export const videoStatusSchema = z.enum(["queued", "downloading", "transcribing", "extracting", "ready", "failed"]);
export type VideoStatus = z.infer<typeof videoStatusSchema>;

export const VIDEO_STATUSES: Record<VideoStatus, string> = {
  queued: "בתור",
  downloading: "מוריד…",
  transcribing: "מתמלל…",
  extracting: "מזהה מקומות…",
  ready: "מוכן",
  failed: "נכשל",
};

export type VideoPlatform = "tiktok" | "instagram" | "upload" | "other";

export const VIDEO_PLATFORMS: Record<VideoPlatform, string> = {
  tiktok: "TikTok",
  instagram: "Reels",
  upload: "קובץ",
  other: "קישור",
};

/** Which platform a pasted link belongs to, or null when it is not a TikTok or Instagram link. */
export function detectVideoPlatform(raw: string): "tiktok" | "instagram" | null {
  let host: string;
  try {
    const u = new URL(raw.trim());
    if (u.protocol !== "https:" && u.protocol !== "http:") return null;
    host = u.hostname.toLowerCase();
  } catch {
    return null;
  }
  if (host === "tiktok.com" || host.endsWith(".tiktok.com")) return "tiktok";
  if (host === "instagram.com" || host.endsWith(".instagram.com")) return "instagram";
  return null;
}

/** Body of POST /api/videos: a pasted link, an uploaded file's storage path, or a retry. */
export const videoImportRequestSchema = z.union([
  z.object({ url: z.url().max(2000) }),
  z.object({ storagePath: z.string().min(1).max(300) }),
  z.object({ retryId: z.uuid() }),
]);
export type VideoImportRequest = z.infer<typeof videoImportRequestSchema>;

/** A row of `video_imports` as the app reads it. */
export type VideoImport = {
  id: string;
  trip_id: string;
  url: string | null;
  platform: VideoPlatform | null;
  status: VideoStatus;
  title: string | null;
  transcript: string | null;
  language: string | null;
  summary: string | null;
  tips: string[];
  error: string | null;
  created_at: string;
  updated_at: string;
};

/** A row of `video_place_candidates`. A candidate with lat/lng was found on the map. */
export type VideoCandidate = {
  id: string;
  video_id: string;
  trip_id: string;
  name: string;
  category: PlaceCategory;
  quote: string | null;
  area_hint: string | null;
  matched_name: string | null;
  address: string | null;
  lat: number | null;
  lng: number | null;
  match_ref: string | null;
  status: "pending" | "accepted" | "rejected";
  place_id: string | null;
  created_at: string;
};
