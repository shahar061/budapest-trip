import type { Metadata } from "next";
import Link from "next/link";
import { getLocale, getTranslations } from "next-intl/server";
import { ContactEmail, InfoList, InfoPage, InfoSection } from "@/components/info-page";
import { DEVELOPER_NAME, TERMS_DATE } from "@/lib/legal";
import { TERMS } from "./content";

export async function generateMetadata(): Promise<Metadata> {
  return { title: TERMS[await getLocale()].title };
}

/** The terms of use. Public: the app asks everyone to agree to them, and the stores can check them. */
export default async function TermsPage() {
  const [locale, t] = [await getLocale(), await getTranslations("app")];
  const terms = TERMS[locale];
  const fill = (text: string) =>
    text.replaceAll("{app}", t("name")).replaceAll("{developer}", DEVELOPER_NAME ?? "[developer name]");
  const date = new Intl.DateTimeFormat(locale, { dateStyle: "long", timeZone: "UTC" }).format(new Date(TERMS_DATE));
  return (
    <InfoPage title={terms.title} note={terms.updated.replace("{date}", date)}>
      <p className="leading-relaxed">{fill(terms.intro)}</p>
      {terms.sections.map((s) => (
        <InfoSection key={s.title} id={s.id} title={s.title}>
          {s.text?.map((p) => <p key={p}>{fill(p)}</p>)}
          {s.items && <InfoList items={s.items.map(fill)} />}
          {s.contact && <p><ContactEmail /></p>}
        </InfoSection>
      ))}
      <p><Link href={`/privacy?lang=${locale}`} className="font-medium text-accent-ink underline">{terms.privacy}</Link></p>
    </InfoPage>
  );
}
