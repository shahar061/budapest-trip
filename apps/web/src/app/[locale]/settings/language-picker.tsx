"use client";

import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { useLocale, useTranslations } from "next-intl";
import { isLocale, isLocalePref, LANG_COOKIE, LANG_COOKIE_MAX_AGE, resolveLocale, type LocalePref } from "@/i18n/locales";
import { createClient } from "@/lib/supabase/client";

/** Each language is named in itself, so anyone can find theirs. Those picked in the mobile app that the website lacks show only when chosen. */
const OPTIONS: { value: LocalePref; native?: string }[] = [
  { value: "he", native: "עברית" },
  { value: "en", native: "English" },
  { value: "de", native: "Deutsch" },
  { value: "es", native: "Español" },
  { value: "pt", native: "Português (Brasil)" },
  { value: "it", native: "Italiano" },
  { value: "auto" },
];

function cookiePref(): LocalePref | undefined {
  const value = document.cookie.match(new RegExp(`(?:^|; )${LANG_COOKIE}=([^;]*)`))?.[1];
  return isLocalePref(value) ? value : undefined;
}

function saveCookiePref(value: LocalePref) {
  document.cookie = `${LANG_COOKIE}=${value}; path=/; max-age=${LANG_COOKIE_MAX_AGE}; samesite=lax`;
}

/**
 * Saves the choice to user_settings (so the phone follows), mirrors it in the `lang` cookie that
 * src/proxy.ts reads, and reloads when the page's language changes: each language has its own
 * prerendered root layout, so the switch needs a full load.
 */
export function LanguagePicker() {
  const t = useTranslations("settings");
  const locale = useLocale();
  const [pref, setPref] = useState<LocalePref | null>(null);
  const [saving, setSaving] = useState(false);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    let live = true;
    createClient()
      .from("user_settings")
      .select("locale")
      .maybeSingle()
      .then(({ data, error }) => {
        if (!live) return;
        // Offline: the cookie is the last setting this browser saw.
        setPref(error ? (cookiePref() ?? null) : ((data?.locale as LocalePref | null) ?? "auto"));
      });
    return () => {
      live = false;
    };
  }, []);

  async function choose(value: LocalePref) {
    if (saving || value === pref) return;
    setSaving(true);
    setFailed(false);
    const supabase = createClient();
    const { data: claims } = await supabase.auth.getClaims();
    const userId = claims?.claims.sub;
    const { error } = userId
      ? await supabase.from("user_settings").upsert({
          user_id: userId,
          locale: value === "auto" ? null : value,
          updated_at: new Date().toISOString(),
        })
      : { error: new Error("signed out") };
    if (error) {
      console.error("save language failed", { error: error.message });
      setFailed(true);
      setSaving(false);
      return;
    }
    saveCookiePref(value);
    setPref(value);
    if (resolveLocale(value, navigator.languages.join(",")) !== locale) window.location.reload();
    else setSaving(false);
  }

  return (
    <div className="flex flex-col gap-2">
      <div role="radiogroup" aria-label={t("language")} className="flex flex-col gap-2">
        {OPTIONS.filter(({ value }) => value === "auto" || isLocale(value) || value === pref).map(({ value, native }) => {
          const checked = pref === value;
          return (
            <button key={value} type="button" role="radio" aria-checked={checked} disabled={saving}
              lang={native ? value : undefined} onClick={() => choose(value)}
              className={`flex h-14 items-center justify-between rounded-2xl border px-4 text-start transition-colors ${
                checked ? "border-teal bg-teal-tint font-bold" : "border-line bg-surface hover:border-teal"}`}>
              <span>{native ?? t("auto")}</span>
              {checked && (
                <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                  strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" className="text-teal">
                  <path d="M5 12l5 5L20 7" />
                </svg>
              )}
            </button>
          );
        })}
      </div>
      {saving && <p className="text-sm text-muted">{t("saving")}</p>}
      {failed && <p role="alert" className="text-sm text-[#8F3414]">{t("saveFailed")}</p>}
    </div>
  );
}

/** Back to where the user came from, or the trips list when the page was opened directly. */
export function BackButton({ label }: { label: string }) {
  const router = useRouter();
  return (
    <button type="button" aria-label={label}
      onClick={() => (window.history.length > 1 ? router.back() : router.push("/"))}
      className="btn size-10 rounded-full border border-line bg-surface text-ink hover:bg-ground">
      <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
        strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="rtl:-scale-x-100">
        <path d="M15 18l-6-6 6-6" />
      </svg>
    </button>
  );
}
