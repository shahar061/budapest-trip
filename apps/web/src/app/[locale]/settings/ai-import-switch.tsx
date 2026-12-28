"use client";

import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";
import { readAiPermission, saveAiPermission } from "@/lib/videos/ai-permission";

/** Gives or takes back the permission to send imports to outside AI. The text says who gets them. */
export function AiImportSwitch() {
  const t = useTranslations("settings");
  const [allowed, setAllowed] = useState<boolean | null>(null);
  const [saving, setSaving] = useState(false);
  const [note, setNote] = useState<"off" | "failed" | null>(null);

  useEffect(() => {
    let live = true;
    readAiPermission().then((value) => live && setAllowed(value));
    return () => {
      live = false;
    };
  }, []);

  async function toggle() {
    const next = !allowed;
    setSaving(true);
    setNote(null);
    const saved = await saveAiPermission(next);
    if (saved) setAllowed(next);
    setNote(saved ? (next ? null : "off") : "failed");
    setSaving(false);
  }

  return (
    <section className="flex flex-col gap-2">
      <div className="flex items-start justify-between gap-4 rounded-2xl border border-line bg-surface p-4">
        <span className="flex flex-col gap-1">
          <span id="ai-import" className="font-bold">{t("aiImport")}</span>
          <span id="ai-import-hint" className="text-sm text-muted">{t("aiImportHint")}</span>
        </span>
        <button type="button" role="switch" aria-checked={allowed ?? false} aria-labelledby="ai-import" aria-describedby="ai-import-hint"
          disabled={allowed === null || saving} onClick={toggle}
          className={`flex h-8 w-13 shrink-0 items-center rounded-full p-1 transition-colors disabled:opacity-50 ${allowed ? "justify-end bg-accent" : "justify-start bg-muted"}`}>
          <span aria-hidden="true" className="size-6 rounded-full bg-white" />
        </button>
      </div>
      {note && (
        <p role="status" className={`text-sm ${note === "failed" ? "text-[#8F3414]" : "text-muted"}`}>
          {t(note === "failed" ? "saveFailed" : "aiImportOff")}
        </p>
      )}
    </section>
  );
}
