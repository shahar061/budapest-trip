"use client";

import { Select } from "@/components/pick-menu";
import { useTranslations } from "next-intl";
import { useState } from "react";
import { newCustomItemSchema } from "@trip/core";
import { useTripData } from "@/lib/trip-data";

const field = "h-10 rounded-lg border border-line bg-surface px-2 text-sm";
const KINDS = ["note", "flight", "transport"] as const;

/** Adds a hand-entered note / flight / transport item to a day. Hotels are added on the לינה tab. */
export function CustomItemForm({ day, onDone }: { day: string; onDone?: () => void }) {
  const t = useTranslations("schedule");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const { addCustomItem } = useTripData();
  const [error, setError] = useState<string | null>(null);

  async function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const fd = new FormData(form);
    const time = String(fd.get("time") ?? "");
    const notes = String(fd.get("notes") ?? "").trim();
    const parsed = newCustomItemSchema.safeParse({
      kind: fd.get("kind"),
      title: String(fd.get("title") ?? ""),
      startTime: time || undefined,
      notes: notes || undefined,
    });
    if (!parsed.success) {
      setError(t("titleNeeded"));
      return;
    }
    setError(null);
    await addCustomItem(day, parsed.data);
    form.reset();
    onDone?.();
  }

  return (
    <form onSubmit={submit} className="flex flex-col gap-2 rounded-xl border border-dashed border-line bg-ground/60 p-3">
      <div className="flex flex-wrap gap-2">
        <Select name="kind" label={t("kind")} defaultValue="note" className={field}
          options={KINDS.map((k) => ({ value: k, label: tl(`itemKind.${k}`) }))} />
        <input name="title" aria-label={t("title")} placeholder={t("titleExample")} maxLength={200} className={`${field} min-w-0 flex-[1_1_9rem]`} />
        <input name="time" type="time" aria-label={t("time")} className={`${field} tabular-nums`} />
      </div>
      <div className="flex gap-2">
        <input name="notes" aria-label={t("details")} placeholder={t("detailsOptional")} maxLength={2000} className={`${field} min-w-0 flex-1`} />
        <button type="submit" className="btn btn-dark h-10 shrink-0 rounded-lg px-3 text-sm">{tc("add")}</button>
      </div>
      {error && <p role="alert" className="text-xs text-[#8F3414]">{error}</p>}
    </form>
  );
}
