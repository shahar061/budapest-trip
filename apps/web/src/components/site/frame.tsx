import Image from "next/image";
import Link from "next/link";
import { getLocale, getTranslations } from "next-intl/server";
import { CONTACT_EMAIL, DEVELOPER_NAME } from "@/lib/legal";

/** The side padding and width every band of the public pages shares. */
export const SITE_WIDTH = "mx-auto w-full max-w-[1160px] px-[clamp(20px,4vw,40px)]";

/** Logo, support, the other language and sign-in, in white over a dark sky. `path` is the page it is on. */
export async function SiteHeader({ path }: { path: "/" | "/support" }) {
  const [locale, t] = [await getLocale(), await getTranslations("site")];
  const other = locale === "he" ? "en" : "he";
  const link = "flex min-h-11 items-center hover:underline";
  return (
    <header className="mx-auto flex w-full max-w-[1160px] items-center justify-between gap-3 px-[clamp(14px,4vw,40px)] py-[22px] text-white">
      <Link href={`/?lang=${locale}`} className="flex min-h-11 items-center gap-2.5 text-[22px] font-extrabold">
        <Image src="/icons/icon-192.png" alt="" width={36} height={36} className="rounded-[9px]" />
        {t("name")}
      </Link>
      <nav className="flex items-center gap-[clamp(12px,2vw,26px)] text-[15px] font-semibold sm:text-base">
        <Link href={`/support?lang=${locale}`} className={link}>{t("support")}</Link>
        {/* A full page load: the language is set on <html>. */}
        <a href={`${path}?lang=${other}`} lang={other} hrefLang={other} className={link}>{t("otherLanguage")}</a>
        <Link href="/login" className="flex min-h-11 items-center rounded-[14px] bg-white px-3.5 text-site-ink hover:bg-site-violet-tint">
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
