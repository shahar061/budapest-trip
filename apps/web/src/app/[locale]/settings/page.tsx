import type { Metadata } from "next";
import Link from "next/link";
import { getTranslations } from "next-intl/server";
import { AiImportSwitch } from "./ai-import-switch";
import { BackButton, LanguagePicker } from "./language-picker";

export async function generateMetadata(): Promise<Metadata> {
  return { title: (await getTranslations("settings"))("title") };
}

/** The user's own settings, the same on every trip and every device (user_settings). */
export default async function SettingsPage() {
  const t = await getTranslations("settings");
  return (
    <main className="mx-auto flex min-h-dvh max-w-md flex-col gap-6 px-4 py-10">
      <div className="flex items-center gap-3">
        <BackButton label={t("back")} />
        <h1 className="font-display text-3xl font-bold">{t("title")}</h1>
      </div>
      <section className="flex flex-col gap-2">
        <h2 className="font-display text-lg font-bold">{t("language")}</h2>
        <p className="text-sm text-muted">{t("languageHint")}</p>
        <LanguagePicker />
      </section>
      <AiImportSwitch />
      <nav className="flex flex-col items-start gap-3 border-t border-line pt-6">
        <Link href="/terms" className="text-accent-ink underline">{t("terms")}</Link>
        <Link href="/privacy" className="text-accent-ink underline">{t("privacy")}</Link>
        <Link href="/delete-account" className="text-accent-ink underline">{t("deleteAccount")}</Link>
      </nav>
    </main>
  );
}
