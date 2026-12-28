import type { Metadata } from "next";
import Link from "next/link";
import { getLocale, getTranslations } from "next-intl/server";
import { ContactEmail, InfoList, InfoPage, InfoSection } from "@/components/info-page";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("deleteAccount"))("title") };
}

/**
 * How to delete an account, in the app or without it. Public: Google Play asks for this page's
 * address (App content > Data safety), and it must work for someone who no longer has the app.
 */
export default async function DeleteAccountPage() {
  const [locale, t, app] = [await getLocale(), await getTranslations("deleteAccount"), await getTranslations("app")];
  const name = app("name");
  return (
    <InfoPage title={t("title")} note={name}>
      <p className="leading-relaxed">{t("intro", { app: name })}</p>
      <InfoSection title={t("inApp")}>
        <InfoList ordered items={[t("step1"), t("step2"), t("step3")]} />
      </InfoSection>
      <InfoSection title={t("byEmail")}>
        <p>{t("byEmailText")} <ContactEmail subject={t("subject")} /></p>
        <p>{t("byEmailTime")}</p>
      </InfoSection>
      <InfoSection title={t("gone")}><InfoList items={[t("gone1"), t("gone2"), t("gone3"), t("gone4")]} /></InfoSection>
      <InfoSection title={t("stays")}><InfoList items={[t("stays1"), t("stays2")]} /></InfoSection>
      <p><Link href={`/privacy?lang=${locale}`} className="font-medium text-accent-ink underline">{t("policy")}</Link></p>
    </InfoPage>
  );
}
