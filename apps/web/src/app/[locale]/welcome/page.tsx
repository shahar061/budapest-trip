import type { Metadata } from "next";
import Link from "next/link";
import { getLocale, getTranslations } from "next-intl/server";
import { SiteFooter, SiteHeader, SITE_WIDTH } from "@/components/site/frame";
import { DayPreview, ExpensesPreview, ImportPreview, PhonePreview, TicketsPreview } from "@/components/site/previews";
import { NightBeach, Stars, SunsetBeach } from "@/components/site/scenes";
import { APP_STORE_URL, GOOGLE_PLAY_URL } from "@/lib/legal";
import { siteMetadata } from "@/lib/site";
import { HOME } from "./content";

export async function generateMetadata(): Promise<Metadata> {
  const [locale, t] = [await getLocale(), await getTranslations("app")];
  const home = HOME[locale];
  const name = t("name");
  return siteMetadata({ path: "/", locale, title: `${name}: ${home.title}`, description: home.intro.replaceAll("{app}", name) });
}

const PAIR = `${SITE_WIDTH} grid items-center gap-14 md:grid-cols-2`;
const H2 = "text-[clamp(28px,3.6vw,42px)] leading-[1.12] font-extrabold text-balance";
const TEXT = "mt-3.5 max-w-[32em] text-lg leading-[1.55]";

/**
 * The public home page. src/proxy.ts shows it at "/" to signed-out visitors; signed-in users get
 * their trips there. Google's sign-in review reads it, so it must stay open to everyone, say what
 * the app does and why it asks for account details, and link to the privacy policy.
 */
export default async function WelcomePage() {
  const [locale, t] = [await getLocale(), await getTranslations("app")];
  const home = HOME[locale];
  const fill = (text: string) => text.replaceAll("{app}", t("name"));
  const store = "inline-flex min-h-[52px] items-center rounded-[18px] bg-white px-[26px] text-[17px] font-bold text-site-ink hover:bg-site-violet-tint";
  return (
    <div className="overflow-x-clip bg-site-ground font-display text-site-ink">
      <div className="relative bg-linear-[180deg,var(--color-site-deep)_0%,var(--color-site-violet)_38%,var(--color-site-coral)_74%,#ff8a5c_100%]">
        <SunsetBeach />
        <div className="relative">
          <SiteHeader path="/" />
          <main className={`${SITE_WIDTH} flex flex-wrap items-start justify-between gap-10 pt-11 text-white`}>
            <div className="max-w-[620px] min-w-0 flex-[1_1_460px] pb-[330px] md:pb-[min(27vw,350px)]">
              <h1 className="text-[clamp(42px,6.2vw,80px)] leading-[1.02] font-black text-balance">{home.title}</h1>
              <p className="mt-[22px] mb-[26px] max-w-[27em] text-xl leading-normal">{fill(home.intro)}</p>
              {APP_STORE_URL || GOOGLE_PLAY_URL ? (
                <div className="flex flex-wrap gap-3">
                  {APP_STORE_URL && <a href={APP_STORE_URL} className={store}>{home.iphone}</a>}
                  {GOOGLE_PLAY_URL && <a href={GOOGLE_PLAY_URL} className={store}>{home.android}</a>}
                </div>
              ) : (
                <p className="text-[17px] font-semibold">{home.soon}</p>
              )}
            </div>
            <div className="mx-auto -mb-[70px] max-w-full"><PhonePreview text={home.preview} /></div>
          </main>
        </div>
      </div>
      <section className="bg-site-sun pt-[130px] pb-[84px]">
        <div className={PAIR}>
          <div>
            <h2 className={H2}>{home.places.title}</h2>
            <p className={`${TEXT} text-site-sun-ink`}>{fill(home.places.text)}</p>
          </div>
          <ImportPreview text={home.preview} />
        </div>
      </section>
      <section className="py-24">
        <div className={PAIR}>
          <div className="md:order-2">
            <h2 className={H2}>{home.days.title}</h2>
            <p className={`${TEXT} text-site-muted`}>{fill(home.days.text)}</p>
          </div>
          <DayPreview text={home.preview} />
        </div>
        <div className={`${PAIR} mt-24`}>
          <div>
            <h2 className={H2}>{home.group.title}</h2>
            <p className={`${TEXT} text-site-muted`}>{fill(home.group.text)}</p>
          </div>
          <ExpensesPreview text={home.preview} locale={locale} />
        </div>
      </section>
      <section className={`${SITE_WIDTH} pb-24`}>
        <div className="max-w-[760px]">
          <h2 className="text-2xl leading-tight font-extrabold">{home.signIn.title}</h2>
          <p className="mt-3 text-[17px] leading-relaxed text-site-muted">
            {fill(home.signIn.text)}{" "}
            <Link href={`/privacy?lang=${locale}`} className="font-semibold text-site-ink underline">{home.signIn.policy}</Link>
          </p>
        </div>
      </section>
      <section className="relative bg-site-ink pt-[100px] pb-[250px] text-white">
        <Stars />
        <NightBeach />
        <div className={`${PAIR} relative`}>
          <div>
            <h2 className={H2}>{home.offline.title}</h2>
            <p className={`${TEXT} text-[#d9cfef]`}>{fill(home.offline.text)}</p>
          </div>
          <TicketsPreview text={home.preview} />
        </div>
      </section>
      <SiteFooter className="bg-site-dusk" />
    </div>
  );
}
