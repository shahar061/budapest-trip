"use client";

import { useState } from "react";
import { ITEM_KINDS, newCustomItemSchema } from "@trip/core";
import { useTripData } from "@/lib/trip-data";

const field = "h-10 rounded-lg border border-line bg-surface px-2 text-sm";
const KINDS = ["note", "flight", "lodging", "transport"] as const;

/** Adds a hand-entered note / flight / lodging / transport item to a day. */
export function CustomItemForm({ day, onDone }: { day: string; onDone?: () => void }) {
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
      setError("צריך כותרת.");
      return;
    }
    setError(null);
    await addCustomItem(day, parsed.data);
    form.reset();
    onDone?.();
  }

  return (
    <form onSubmit={submit} className="flex flex-col gap-2 rounded-xl border border-dashed border-line bg-ground/60 p-3">
      <div className="flex gap-2">
        <select name="kind" aria-label="סוג" defaultValue="note" className={field}>
          {KINDS.map((k) => <option key={k} value={k}>{ITEM_KINDS[k]}</option>)}
        </select>
        <input name="title" aria-label="כותרת" placeholder="למשל: טיסה W6 2328 / צ׳ק-אין במלון" maxLength={200} className={`${field} min-w-0 flex-1`} />
        <input name="time" type="time" aria-label="שעה" className={`${field} tabular-nums`} />
      </div>
      <div className="flex gap-2">
        <input name="notes" aria-label="פרטים" placeholder="פרטים (לא חובה)" maxLength={2000} className={`${field} min-w-0 flex-1`} />
        <button type="submit" className="h-10 shrink-0 rounded-lg bg-ink px-3 text-sm font-bold text-white">הוספה</button>
      </div>
      {error && <p role="alert" className="text-xs text-[#8F3414]">{error}</p>}
    </form>
  );
}
