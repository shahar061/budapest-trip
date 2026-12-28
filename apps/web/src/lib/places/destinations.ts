import type { TripStop } from "@trip/core";
import type { Locale } from "@/i18n/locales";

/** A destination the user can pick on /setup, with everything the trip row needs filled in. */
export type DestinationOption = TripStop & {
  timezone: string;
  /** "בודפשט, הונגריה" */
  label: string;
  /** Empty when the country isn't in COUNTRY_CURRENCY: the form then asks for it. */
  localCurrency: string;
};

type OpenMeteoResult = {
  name: string;
  latitude: number;
  longitude: number;
  country_code?: string;
  country?: string;
  admin1?: string;
  timezone?: string;
  feature_code?: string;
};

/**
 * Cities and regions matching `query`, from Open-Meteo's geocoder (GeoNames data, free, no key,
 * understands Hebrew), named in `locale`. It returns the timezone with each result, which is the hard part.
 */
export async function searchDestinations(query: string, locale: Locale): Promise<DestinationOption[]> {
  const url = new URL("https://geocoding-api.open-meteo.com/v1/search");
  url.searchParams.set("name", query);
  url.searchParams.set("count", "6");
  url.searchParams.set("language", locale);
  url.searchParams.set("format", "json");
  const res = await fetch(url, { signal: AbortSignal.timeout(8_000) });
  if (!res.ok) throw new Error(`open-meteo geocoding HTTP ${res.status}`);
  const body = (await res.json()) as { results?: OpenMeteoResult[] };
  return (body.results ?? [])
    .filter((r) => r.country_code && r.timezone)
    .map((r) => {
      const countryCode = r.country_code!.toUpperCase();
      const where = [r.admin1 && r.admin1 !== r.name ? r.admin1 : null, r.country].filter(Boolean).join(", ");
      return {
        label: where ? `${r.name}, ${where}` : r.name,
        destination: r.name,
        countryCode,
        lat: r.latitude,
        lng: r.longitude,
        bbox: cityBox(r.latitude, r.longitude),
        timezone: r.timezone!,
        localCurrency: COUNTRY_CURRENCY[countryCode] ?? "",
      };
    });
}

/**
 * A box of about 35 × 35 km around a city center (west, south, east, north). Place search keeps
 * only results inside it, so "Central Market" finds the one in this city and not another country's.
 */
export function cityBox(lat: number, lng: number): [number, number, number, number] {
  const dLat = 0.16;
  const dLng = Math.min(0.16 / Math.cos((lat * Math.PI) / 180), 1);
  const r = (n: number) => Math.round(n * 1000) / 1000;
  return [r(lng - dLng), r(lat - dLat), r(lng + dLng), r(lat + dLat)];
}

const EURO = ["AD", "AT", "BE", "BG", "CY", "DE", "EE", "ES", "FI", "FR", "GR", "HR", "IE", "IT", "LT", "LU", "LV", "MC", "ME", "MT", "NL", "PT", "SI", "SK", "SM", "VA", "XK"];

/**
 * Local currency by country, for the currencies the ECB publishes rates for (the expenses tab can
 * only convert those). Any other country: the setup form asks.
 */
const COUNTRY_CURRENCY: Record<string, string> = {
  ...Object.fromEntries(EURO.map((c) => [c, "EUR"])),
  AU: "AUD", BR: "BRL", CA: "CAD", CH: "CHF", LI: "CHF", CN: "CNY", CZ: "CZK", DK: "DKK", GB: "GBP",
  HK: "HKD", HU: "HUF", ID: "IDR", IL: "ILS", IN: "INR", IS: "ISK", JP: "JPY", KR: "KRW", MX: "MXN",
  MY: "MYR", NO: "NOK", NZ: "NZD", PH: "PHP", PL: "PLN", RO: "RON", SE: "SEK", SG: "SGD", TH: "THB",
  TR: "TRY", US: "USD", ZA: "ZAR",
};
