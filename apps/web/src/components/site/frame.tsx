import Image from "next/image";
import Link from "next/link";
import { getLocale, getTranslations } from "next-intl/server";
import { LANGUAGE_NAMES, LOCALES } from "@/i18n/locales";
import { CONTACT_EMAIL, DEVELOPER_NAME } from "@/lib/legal";

/** The side padding and width every band of the public pages shares. */
export const SITE_WIDTH = "mx-auto w-full max-w-[1160px] px-[clamp(20px,4vw,40px)]";

/** Logo, support, the language menu and sign-in, in white over a dark sky. `path` is the page it is on. */
export async function SiteHeader({ path }: { path: "/" | "/support" }) {
  const [locale, t] = [await getLocale(), await getTranslations("site")];
  const link = "flex min-h-11 items-center hover:underline";
  return (
    <header className="mx-auto flex w-full max-w-[1160px] items-center justify-between gap-3 px-[clamp(14px,4vw,40px)] py-[22px] text-white">
      <Link href={`/?lang=${locale}`} className="flex min-h-11 items-center gap-2.5 text-[22px] font-extrabold">
        <Image src="/icons/icon-192.png" alt="" width={36} height={36} className="rounded-[9px]" />
        {t("name")}
      </Link>
      <nav className="flex items-center gap-[clamp(12px,2vw,26px)] text-[15px] font-semibold sm:text-base">
        {/* The smallest phones have room for it only in the footer. */}
        <Link href={`/support?lang=${locale}`} className={`${link} max-[374px]:hidden`}>{t("support")}</Link>
        <details className="group relative">
          <summary aria-label={`${t("language")}: ${LANGUAGE_NAMES[locale]}`}
            className="flex min-h-11 cursor-pointer list-none items-center gap-1 hover:underline [&::-webkit-details-marker]:hidden">
            {locale.toUpperCase()}
            <svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
              strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" className="group-open:rotate-180">
              <path d="M6 9l6 6 6-6" />
            </svg>
          </summary>
          <ul className="absolute end-0 top-full z-20 w-max rounded-[14px] bg-white p-1.5 text-site-ink shadow-lg">
            {LOCALES.map((code) => (
              <li key={code}>
                {/* A full page load: the language is set on <html>. */}
                <a href={`${path}?lang=${code}`} lang={code} hrefLang={code} aria-current={code === locale ? "true" : undefined}
                  className="flex min-h-11 items-center rounded-[10px] px-3.5 hover:bg-site-violet-tint aria-[current]:font-extrabold">
                  {LANGUAGE_NAMES[code]}
                </a>
              </li>
            ))}
          </ul>
        </details>
        <Link href="/login" className="flex min-h-11 items-center whitespace-nowrap rounded-[14px] bg-white px-3.5 text-site-ink hover:bg-site-violet-tint">
          {t("signIn")}
        </Link>
      </nav>
    </header>
  );
}

export async function SiteFooter({ className }: { className: string }) {
  const [locale, t] = [await getLocale(), await getTranslations("site")];
  const link = "flex min-h-11 items-center underline";
  return (
    <footer className={`text-white ${className}`}>
      <div className={`${SITE_WIDTH} flex flex-wrap items-center gap-x-7 gap-y-2 py-7 text-[15px]`}>
        {DEVELOPER_NAME && <span className="me-auto">{t("madeBy", { developer: DEVELOPER_NAME })}</span>}
        <Link href={`/support?lang=${locale}`} className={link}>{t("support")}</Link>
        <Link href={`/privacy?lang=${locale}`} className={link}>{t("privacy")}</Link>
        <Link href={`/terms?lang=${locale}`} className={link}>{t("terms")}</Link>
        <Link href={`/delete-account?lang=${locale}`} className={link}>{t("deleteAccount")}</Link>
        {CONTACT_EMAIL && <a dir="ltr" href={`mailto:${CONTACT_EMAIL}`} className={link}>{CONTACT_EMAIL}</a>}
      </div>
    </footer>
  );
}
