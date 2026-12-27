import type { Metadata } from "next";
import Link from "next/link";
import { getLocale, getTranslations } from "next-intl/server";
import { SiteFooter, SiteHeader, SITE_WIDTH } from "@/components/site/frame";
import { SiteIcon } from "@/components/site/previews";
import { Horizon } from "@/components/site/scenes";
import { CONTACT_EMAIL } from "@/lib/legal";
import { siteMetadata } from "@/lib/site";
import { SUPPORT } from "./content";

export async function generateMetadata(): Promise<Metadata> {
  const [locale, t] = [await getLocale(), await getTranslations()];
  const name = t("app.name");
  return siteMetadata({
    path: "/support", locale,
    title: `${t("site.support")} · ${name}`,
    description: SUPPORT[locale].description.replaceAll("{app}", name),
  });
}

/** Help and contact. Public: it is the support address on both store listings. */
export default async function SupportPage() {
  const [locale, t] = [await getLocale(), await getTranslations("app")];
  const support = SUPPORT[locale];
  return (
    <div className="flex min-h-dvh flex-col overflow-x-clip bg-site-ground font-display text-site-ink">
      <div className="bg-linear-[180deg,var(--color-site-deep)_0%,var(--color-site-violet)_60%,var(--color-site-coral)_100%]">
        <SiteHeader path="/support" />
        <h1 className={`${SITE_WIDTH} py-9 text-[clamp(38px,5vw,60px)] leading-[1.05] font-black text-white`}>{support.title}</h1>
        <Horizon />
      </div>
      <main className={`${SITE_WIDTH} grid flex-1 items-start gap-12 pt-11 pb-[90px] md:grid-cols-[minmax(280px,1fr)_minmax(0,2.2fr)]`}>
        {CONTACT_EMAIL && (
          <section className="rounded-[32px] bg-site-sun p-7">
            <h2 className="text-[26px] font-extrabold">{support.write.title}</h2>
            <p className="mt-2.5 mb-[18px] text-[17px] leading-[1.55] text-site-sun-ink">{support.write.text}</p>
            <a href={`mailto:${CONTACT_EMAIL}`} className="flex min-h-[52px] items-center justify-center gap-2.5 rounded-[18px] bg-site-ink px-6 text-[17px] font-bold text-white hover:bg-site-deep">
              <SiteIcon name="mail" size={20} />{support.write.button}
            </a>
            <p dir="ltr" className="mt-3.5 text-center font-semibold">{CONTACT_EMAIL}</p>
          </section>
        )}
        <div className="flex min-w-0 flex-col gap-11">
          {support.groups.map((group) => (
            <section key={group.title} className="flex flex-col gap-2.5">
              <h2 className="mb-1.5 text-[26px] font-extrabold">{group.title}</h2>
              {group.questions.map(({ q, a, link }) => (
                <details key={q} className="rounded-[20px] bg-white px-[22px]">
                  <summary className="py-[18px] text-lg leading-[1.4] font-bold">{q}</summary>
                  <p className="pb-[22px] text-[17px] leading-relaxed text-site-muted">
                    {a.replaceAll("{app}", t("name"))}
                    {link && <> <Link href={`${link.href}?lang=${locale}`} className="font-semibold text-site-coral-ink underline">{link.text}</Link></>}
                  </p>
                </details>
              ))}
            </section>
          ))}
        </div>
      </main>
      <SiteFooter className="bg-site-ink" />
    </div>
  );
}
