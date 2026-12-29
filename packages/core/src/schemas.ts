import { z } from "zod";
import type { TravelMode } from "./routes";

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

export const placeSourceSchema = z.enum(["manual", "video", "article", "suggestion"]);
export type PlaceSource = z.infer<typeof placeSourceSchema>;

/** An ISO 4217 code ("HUF", "EUR", "JPY"). Which ones a trip uses comes from the trip row. */
export const currencySchema = z.string().regex(/^[A-Z]{3}$/);
export type Currency = string;

/**
 * Currencies with daily rates from the ECB (Frankfurter). A trip's home currency must be one of
 * them; a local currency outside the list is allowed, but its expenses can't be converted.
 */
export const RATE_CURRENCIES: readonly string[] = [
  "AUD", "BRL", "CAD", "CHF", "CNY", "CZK", "DKK", "EUR", "GBP", "HKD", "HUF", "IDR", "ILS", "INR", "ISK",
  "JPY", "KRW", "MXN", "MYR", "NOK", "NZD", "PHP", "PLN", "RON", "SEK", "SGD", "THB", "TRY", "USD", "ZAR",
];

/** One city or region on a trip's route. */
export const tripStopSchema = z.object({
  destination: z.string().trim().min(1).max(120),
  countryCode: z.string().regex(/^[A-Z]{2}$/),
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
  /** west, south, east, north */
  bbox: z.tuple([z.number(), z.number(), z.number(), z.number()]).nullable(),
});
export type TripStop = z.infer<typeof tripStopSchema>;

/** The most cities one trip can have. */
export const MAX_TRIP_STOPS = 12;

/**
 * Where a trip goes: everything the app used to assume about Budapest. With several stops, the
 * top-level fields describe the whole trip: `destination` names them all, the point is the first
 * stop and `bbox` covers every stop. Timezone and currencies are the trip's, set from the first stop.
 */
export const tripDestinationSchema = tripStopSchema.extend({
  destination: z.string().trim().min(1).max(300),
  stops: z.array(tripStopSchema).min(1).max(MAX_TRIP_STOPS),
  timezone: z.string().min(1).max(64),
  localCurrency: currencySchema,
  homeCurrency: currencySchema,
});
export type TripDestination = z.infer<typeof tripDestinationSchema>;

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

/** Hebrew labels for document kinds, in the order the wallet groups them. */
export const DOCUMENT_KINDS: Record<DocumentKind, string> = {
  flight: "טיסות",
  lodging: "לינה",
  ticket: "כרטיסים",
  insurance: "ביטוח",
  passport: "דרכונים",
  other: "אחר",
};

/** Largest file the `documents` bucket accepts (its file_size_limit). */
export const DOCUMENT_MAX_BYTES = 20 * 1024 * 1024;
/** File types the upload form accepts. */
export const DOCUMENT_ACCEPT = "application/pdf,image/*";

/** Metadata for a new document; the file itself goes straight to Storage. */
export const newDocumentSchema = z.object({
  kind: documentKindSchema,
  title: z.string().trim().min(1).max(200),
  relevantOn: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).optional(),
  itineraryItemId: z.string().uuid().optional(),
  /** The hotel this document belongs to (its voucher or confirmation). */
  stayId: z.string().uuid().optional(),
  isSensitive: z.boolean(),
  availableOffline: z.boolean(),
});
export type NewDocument = z.infer<typeof newDocumentSchema>;

/** A row of `documents`. The file lives in the private `documents` bucket at `storage_path` (`<trip_id>/<file>`). */
export type TripDocument = {
  id: string;
  trip_id: string;
  kind: DocumentKind;
  title: string;
  storage_path: string;
  mime_type: string | null;
  size_bytes: number | null;
  relevant_on: string | null;
  itinerary_item_id: string | null;
  stay_id: string | null;
  is_sensitive: boolean;
  available_offline: boolean;
  uploaded_by: string | null;
  created_at: string;
};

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
export const PLACE_SOURCES = { manual: "ידני", video: "מסרטון", article: "מכתבה", suggestion: "הצעה" } as const;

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
  /** How to get here from the previous stop. Null: picked from the distance (walk when close, else transit). */
  travel_mode: TravelMode | null;
  created_at: string;
};

export const ITEM_KINDS: Record<ItemKind, string> = {
  place: "מקום",
  flight: "טיסה",
  lodging: "לינה",
  transport: "תחבורה",
  note: "הערה",
};

/** A hand-entered schedule item that is not a place (note, flight, transport). Hotels live on the לינה tab. */
export const newCustomItemSchema = z.object({
  kind: z.enum(["note", "flight", "transport"]),
  title: z.string().trim().min(1).max(200),
  startTime: z.string().regex(/^\d{2}:\d{2}$/).optional(),
  durationMinutes: z.number().int().positive().max(24 * 60).optional(),
  notes: z.string().max(2000).optional(),
});
export type NewCustomItem = z.infer<typeof newCustomItemSchema>;

/** One colour per trip day, in order. Day 7+ wraps around. */
export const DAY_COLORS = ["#C2183E", "#7B2FF7", "#0B7450", "#1A5796", "#8A4F00", "#B02E8A"] as const;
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
  /** Short title for the import list. This and the other written fields are in the importer's language. */
  title: z.string(),
  /** ISO 639-1 code of the spoken language. */
  language: z.string(),
  /** Transcript in the spoken language. */
  transcript: z.string(),
  /** Summary, 1-3 sentences. */
  summary: z.string(),
  places: z.array(
    z.object({
      /** The place's own name as locals write it (Latin script), so the map search can find it. */
      name: z.string(),
      category: placeCategorySchema,
      /** What the video says about it. */
      quote: z.string(),
      /** Street, district or landmark mentioned near it, if any. */
      area_hint: z.string().optional(),
    }),
  ),
  /** Practical tips from the video. */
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

/** Where an import came from. "article" is any other web link, read as text; "text" is pasted text. */
export type VideoPlatform = "tiktok" | "instagram" | "upload" | "article" | "text" | "other";

export const VIDEO_PLATFORMS: Record<VideoPlatform, string> = {
  tiktok: "TikTok",
  instagram: "Reels",
  upload: "קובץ",
  article: "כתבה",
  text: "טקסט שהודבק",
  other: "קישור",
};

/** Imports that are read as text (an article or pasted text) rather than watched as a video. */
export function isTextImport(platform: VideoPlatform | null): boolean {
  return platform === "article" || platform === "text";
}

/** Status label for one import: text imports are read, not downloaded and transcribed. */
export function importStatusLabel(status: VideoStatus, platform: VideoPlatform | null): string {
  if (isTextImport(platform)) {
    if (status === "downloading") return platform === "article" ? "קורא את הכתבה…" : "קורא את הטקסט…";
    if (status === "transcribing") return "מנתח…";
  }
  return VIDEO_STATUSES[status];
}

/** Pasted text: long enough to name places, short enough for one model call. */
export const PASTED_TEXT_MIN = 80;
export const PASTED_TEXT_MAX = 30_000;

/** Whether a pasted string is an http(s) link at all. Links that aren't TikTok or Instagram are imported as articles. */
export function isWebLink(raw: string): boolean {
  try {
    const u = new URL(raw.trim());
    return u.protocol === "https:" || u.protocol === "http:";
  } catch {
    return false;
  }
}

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

/**
 * Body of POST /api/videos: a pasted link (video or article), an uploaded file's storage path,
 * pasted text (with `retryId` it replaces an article that couldn't be read), or a retry.
 */
export const videoImportRequestSchema = z.union([
  z.object({ url: z.url().max(2000) }),
  z.object({ text: z.string().trim().min(PASTED_TEXT_MIN).max(PASTED_TEXT_MAX), retryId: z.uuid().optional() }),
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

/** Hebrew labels for expense categories, in the order the add form shows them. */
export const EXPENSE_CATEGORIES: Record<ExpenseCategory, string> = {
  food: "אוכל",
  attractions: "אטרקציות",
  transport: "תחבורה",
  shopping: "שופינג",
  lodging: "לינה",
  other: "אחר",
};

const isoDate = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);

/** What the add/edit form sends. The rate is looked up separately and stored with the row. */
export const newExpenseSchema = z.object({
  amount: z.number().positive().max(99_999_999),
  currency: currencySchema,
  category: expenseCategorySchema,
  paidBy: z.string().uuid(),
  spentOn: isoDate,
  description: z.string().trim().max(300).optional(),
  isShared: z.boolean(),
  placeId: z.string().uuid().nullable(),
  itineraryItemId: z.string().uuid().nullable(),
  /** The hotel this expense pays for. Left out when editing keeps the current link. */
  stayId: z.string().uuid().nullable().optional(),
});
export type NewExpense = z.infer<typeof newExpenseSchema>;

/** A row of `expenses`. `rate_to_home` is fixed when the amount, currency or date is entered. */
export type Expense = {
  id: string;
  trip_id: string;
  amount: number;
  currency: Currency;
  rate_to_home: number;
  category: ExpenseCategory;
  description: string | null;
  paid_by: string;
  spent_on: string;
  place_id: string | null;
  itinerary_item_id: string | null;
  stay_id: string | null;
  is_shared: boolean;
  created_at: string;
};

/** Units of home currency per one unit of each currency on a given day. */
export type RatesToHome = { date: string; rates: Record<Currency, number> };
export const ratesDateSchema = isoDate;

/** What the model returns when asked to describe places from the pool: one entry per place, by its number in the list. */
export const placeDescriptionsSchema = z.object({
  places: z.array(z.object({ n: z.number().int(), known: z.boolean(), about: z.string() })),
});

export function placeDescriptionsJsonSchema(): Record<string, unknown> {
  return z.toJSONSchema(placeDescriptionsSchema, { target: "draft-7" }) as Record<string, unknown>;
}
