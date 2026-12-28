import type { Metadata, Viewport } from "next";
import { Frank_Ruhl_Libre, Heebo, Rubik } from "next/font/google";
import { notFound } from "next/navigation";
import { NextIntlClientProvider } from "next-intl";
import { getTranslations } from "next-intl/server";
import { dirOf, isLocale, LOCALES } from "@/i18n/locales";
import "../globals.css";

const heebo = Heebo({ variable: "--font-heebo", subsets: ["hebrew", "latin"] });
const frankRuhl = Frank_Ruhl_Libre({ variable: "--font-frank-ruhl", subsets: ["hebrew", "latin", "latin-ext"], preload: false });
const rubik = Rubik({ variable: "--font-rubik", subsets: ["hebrew", "latin"] });

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("app");
  return {
    title: { default: t("name"), template: `%s · ${t("name")}` },
    description: t("description"),
    appleWebApp: { capable: true, title: t("shortName"), statusBarStyle: "default" },
  };
}

export const viewport: Viewport = {
  themeColor: "#1B1036",
  viewportFit: "cover",
};

/** Every language is prerendered; src/proxy.ts rewrites every page request to one of them. */
export function generateStaticParams() {
  return LOCALES.map((locale) => ({ locale }));
}

export default async function RootLayout({ children, params }: LayoutProps<"/[locale]">) {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  return (
    <html lang={locale} dir={dirOf(locale)} className={`${heebo.variable} ${rubik.variable} ${frankRuhl.variable} h-full antialiased`}>
      <body className="min-h-full">
        <NextIntlClientProvider>{children}</NextIntlClientProvider>
      </body>
    </html>
  );
}
