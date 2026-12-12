import { z } from "zod";
import { currencySchema } from "./schemas";

/** 'hotel' is a booked bed; 'transit' is a night on a flight, train or bus, which still counts as covered. */
export const stayKindSchema = z.enum(["hotel", "transit"]);
export type StayKind = z.infer<typeof stayKindSchema>;

export const stayPaymentSchema = z.enum(["paid", "at_property"]);
export type StayPayment = z.infer<typeof stayPaymentSchema>;

export const STAY_PAYMENTS: Record<StayPayment, string> = {
  paid: "שולם",
  at_property: "תשלום במקום",
};

/** Where people usually book; the form offers these and accepts anything else. */
export const STAY_PROVIDERS = ["Booking.com", "Airbnb", "Expedia", "Hotels.com", "Agoda", "ישירות"] as const;

const isoDate = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const hhmm = z.string().regex(/^\d{2}:\d{2}(:\d{2})?$/);

/** What the add/edit form sends. */
export const newStaySchema = z
  .object({
    kind: stayKindSchema,
    name: z.string().trim().min(1).max(200),
    stopIndex: z.number().int().min(0).max(11).nullable(),
    address: z.string().trim().max(300).optional(),
    lat: z.number().min(-90).max(90).optional(),
    lng: z.number().min(-180).max(180).optional(),
    checkIn: isoDate,
    checkOut: isoDate,
    checkInTime: hhmm.optional(),
    checkOutTime: hhmm.optional(),
    confirmation: z.string().trim().max(100).optional(),
    provider: z.string().trim().max(60).optional(),
    url: z.url().max(2000).optional(),
    phone: z.string().trim().max(40).optional(),
    price: z.number().positive().max(99_999_999).optional(),
    currency: currencySchema.optional(),
    payment: stayPaymentSchema.optional(),
    freeCancelUntil: isoDate.optional(),
    notes: z.string().max(2000).optional(),
  })
  .refine((s) => s.checkOut > s.checkIn, { path: ["checkOut"], message: "check-out must be after check-in" })
  .refine((s) => (s.price === undefined) === (s.currency === undefined), { path: ["currency"], message: "price needs a currency" });
export type NewStay = z.infer<typeof newStaySchema>;

/** A row of `stays`. Nights run from check_in up to, not including, check_out. */
export type Stay = {
  id: string;
  trip_id: string;
  kind: StayKind;
  name: string;
  stop_index: number | null;
  address: string | null;
  lat: number | null;
  lng: number | null;
  check_in: string;
  check_out: string;
  check_in_time: string | null;
  check_out_time: string | null;
  confirmation: string | null;
  provider: string | null;
  url: string | null;
  phone: string | null;
  price: number | null;
  currency: string | null;
  payment: StayPayment | null;
  free_cancel_until: string | null;
  notes: string | null;
  created_at: string;
};

/** The columns a NewStay writes. */
export function stayRow(input: NewStay) {
  return {
    kind: input.kind,
    name: input.name,
    stop_index: input.stopIndex,
    address: input.address ?? null,
    lat: input.lat ?? null,
    lng: input.lng ?? null,
    check_in: input.checkIn,
    check_out: input.checkOut,
    check_in_time: input.checkInTime ?? null,
    check_out_time: input.checkOutTime ?? null,
    confirmation: input.confirmation ?? null,
    provider: input.provider ?? null,
    url: input.url ?? null,
    phone: input.phone ?? null,
    price: input.price ?? null,
    currency: input.price === undefined ? null : (input.currency ?? null),
    payment: input.payment ?? null,
    free_cancel_until: input.freeCancelUntil ?? null,
    notes: input.notes ?? null,
  };
}

/** YYYY-MM-DD plus n days. */
export function addDays(iso: string, n: number): string {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
}

/** Number of nights between two dates. */
export function nightsBetween(checkIn: string, checkOut: string): number {
  return Math.round((Date.parse(`${checkOut}T00:00:00Z`) - Date.parse(`${checkIn}T00:00:00Z`)) / 86_400_000);
}

/** Whether a stay covers the night that starts on `day`. */
export const coversNight = (s: Pick<Stay, "check_in" | "check_out">, day: string) => s.check_in <= day && day < s.check_out;

/** The trip's nights: every day but the last (the night of the last day is at home). */
export function tripNights(days: string[]): string[] {
  return days.slice(0, -1);
}

export type NightCover = {
  night: string;
  /** Stays covering this night; more than one hotel is a double booking. */
  stays: Stay[];
};

/** Each night of the trip and the stays that cover it. */
export function nightCoverage(days: string[], stays: Stay[]): NightCover[] {
  return tripNights(days).map((night) => ({ night, stays: stays.filter((s) => coversNight(s, night)) }));
}

/** Stays in date order. */
export function sortStays(stays: Stay[]): Stay[] {
  return stays.slice().sort((a, b) => a.check_in.localeCompare(b.check_in) || a.created_at.localeCompare(b.created_at));
}
