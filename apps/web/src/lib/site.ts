import type { Metadata } from "next";
import { LOCALES, type Locale } from "@/i18n/locales";

/** The public address of the website, for search engines and link previews. */
export const SITE_URL = "https://tripalm.app";

/** Title, link preview and per-language addresses of a public page. */
export function siteMetadata({ path, locale, title, description }: {
  path: string; locale: Locale; title: string; description: string;
}): Metadata {
  const url = (l: Locale) => `${path}?lang=${l}`;
  return {
    metadataBase: new URL(SITE_URL),
    title: { absolute: title },
    description,
    alternates: {
      canonical: url(locale),
      languages: { ...Object.fromEntries(LOCALES.map((l) => [l, url(l)])), "x-default": path },
    },
    openGraph: {
      type: "website", siteName: "Tripalm", url: url(locale), title, description,
      images: [{ url: "/share.png", width: 1200, height: 630 }],
    },
    twitter: { card: "summary_large_image" },
  };
}
