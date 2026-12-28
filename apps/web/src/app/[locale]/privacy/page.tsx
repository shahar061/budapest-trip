import type { Metadata } from "next";
import Link from "next/link";
import { getLocale, getTranslations } from "next-intl/server";
import { ContactEmail, InfoList, InfoPage, InfoSection } from "@/components/info-page";
import { DEVELOPER_NAME, POLICY_DATE } from "@/lib/legal";
import { POLICY } from "./content";

export async function generateMetadata(): Promise<Metadata> {
  return { title: POLICY[await getLocale()].title };
}

/** The privacy policy. Public: the stores, the app's sign-in screen and its settings link to it. */
export default async function PrivacyPage() {
  const [locale, t] = [await getLocale(), await getTranslations("app")];
  const p = POLICY[locale];
  const fill = (text: string) =>
    text.replaceAll("{app}", t("name")).replaceAll("{developer}", DEVELOPER_NAME ?? "[developer name]");
  const date = new Intl.DateTimeFormat(locale, { dateStyle: "long", timeZone: "UTC" }).format(new Date(POLICY_DATE));
  const entries = (items: { name: string; text: string }[]) => (
    <InfoList items={items.map((i) => <><strong>{i.name}:</strong> {i.text}</>)} />
  );
  return (
    <InfoPage title={p.title} note={p.updated.replace("{date}", date)}>
      <p className="leading-relaxed">{fill(p.intro)}</p>
      <InfoSection title={p.who.title}>
        <p>{fill(p.who.text)}</p>
        <p>{p.who.contact} <ContactEmail /></p>
      </InfoSection>
      <InfoSection title={p.collect.title}>
        {entries(p.collect.items)}
        <p>{p.collect.not}</p>
      </InfoSection>
      <InfoSection title={p.use.title}><InfoList items={p.use.items} /></InfoSection>
      <InfoSection title={p.share.title}>
        <p>{p.share.travelers}</p>
        <p>{p.share.intro}</p>
        {entries(p.share.items)}
        <p>{p.share.no}</p>
      </InfoSection>
      <InfoSection title={p.keep.title}><InfoList items={p.keep.items} /></InfoSection>
      <InfoSection id="delete" title={p.remove.title}>
        <p>{p.remove.text}</p>
        <p><Link href={`/delete-account?lang=${locale}`} className="font-medium text-accent-ink underline">{p.remove.link}</Link></p>
      </InfoSection>
      <InfoSection title={p.protect.title}><p>{p.protect.text}</p></InfoSection>
      <InfoSection title={p.rights.title}><p>{p.rights.text}</p></InfoSection>
      <InfoSection title={p.children.title}><p>{p.children.text}</p></InfoSection>
      <InfoSection title={p.changes.title}><p>{p.changes.text}</p></InfoSection>
    </InfoPage>
  );
}
