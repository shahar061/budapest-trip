"use client";

import { useEffect, useRef, useState } from "react";
import { DOCUMENT_ACCEPT, DOCUMENT_KINDS, newDocumentSchema, type DocumentKind } from "@trip/core";
import { useDocuments } from "@/lib/documents/store";
import { useTripData } from "@/lib/trip-data";
import { dayLabel } from "@/lib/days";

const field = "h-11 rounded-xl border border-line bg-surface px-3";
const label = "text-sm font-medium";

const KIND_FROM_NAME: [RegExp, DocumentKind][] = [
  [/board|flight|טיסה|wizz|elal|el al|ryanair/i, "flight"],
  [/hotel|booking|airbnb|מלון|הזמנה/i, "lodging"],
  [/insur|ביטוח|polic/i, "insurance"],
  [/passport|דרכון/i, "passport"],
  [/ticket|כרטיס/i, "ticket"],
];

/** Upload form. The file goes from the browser straight to Storage, so the 4.5 MB function limit does not apply. */
export function UploadDialog({ open, onClose }: { open: boolean; onClose: () => void }) {
  const { upload } = useDocuments();
  const { days, items, placeById } = useTripData();
  const ref = useRef<HTMLDialogElement>(null);
  const formRef = useRef<HTMLFormElement>(null);
  const [kind, setKind] = useState<DocumentKind>("other");
  const [title, setTitle] = useState("");
  const [day, setDay] = useState("");
  const [itemId, setItemId] = useState("");
  const [sensitive, setSensitive] = useState(false);
  const [errors, setErrors] = useState<string[]>([]);
  const [pending, setPending] = useState(false);

  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) d.showModal();
    if (!open && d.open) d.close();
  }, [open]);

  function reset() {
    formRef.current?.reset();
    setKind("other");
    setTitle("");
    setDay("");
    setItemId("");
    setSensitive(false);
    setErrors([]);
  }

  function pickKind(k: DocumentKind) {
    setKind(k);
    setSensitive(k === "passport");
  }

  function onFile(file: File | undefined) {
    if (!file) return;
    const base = file.name.replace(/\.[^.]+$/, "").replace(/[_-]+/g, " ").trim();
    if (!title) setTitle(base.slice(0, 200));
    const guess = KIND_FROM_NAME.find(([re]) => re.test(file.name))?.[1];
    if (guess && kind === "other") pickKind(guess);
  }

  function onItem(id: string) {
    setItemId(id);
    const item = items.find((i) => i.id === id);
    if (item && !day) setDay(item.day);
  }

  async function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const fd = new FormData(e.currentTarget);
    const file = fd.get("file");
    if (!(file instanceof File) || file.size === 0) {
      setErrors(["בחרו קובץ"]);
      return;
    }
    if (file.type && file.type !== "application/pdf" && !file.type.startsWith("image/")) {
      setErrors(["אפשר להעלות PDF או תמונה"]);
      return;
    }
    const parsed = newDocumentSchema.safeParse({
      kind,
      title,
      relevantOn: day || undefined,
      itineraryItemId: itemId || undefined,
      isSensitive: sensitive,
      availableOffline: fd.get("offline") === "on",
    });
    if (!parsed.success) {
      setErrors(["כותרת: ערך לא תקין"]);
      return;
    }
    setErrors([]);
    setPending(true);
    const ok = await upload(file, parsed.data);
    setPending(false);
    if (ok) {
      reset();
      onClose();
    }
  }

  const itemLabel = (id: string) => {
    const i = items.find((x) => x.id === id)!;
    const name = i.title ?? (i.place_id ? placeById.get(i.place_id)?.name : null) ?? "פריט";
    const d = dayLabel(i.day);
    return `${d.weekday} ${d.full} · ${i.start_time ? `${i.start_time.slice(0, 5)} · ` : ""}${name}`;
  };
  const sortedItems = items.slice().sort((a, b) => a.day.localeCompare(b.day) || a.sort_order - b.sort_order);

  return (
    <dialog ref={ref} onClose={onClose} aria-labelledby="up-title"
      className="m-auto w-[min(100%-2rem,480px)] rounded-2xl bg-surface p-0 text-ink backdrop:bg-ink/40">
      <form ref={formRef} onSubmit={submit} className="flex max-h-[90dvh] flex-col">
        <header className="flex items-center justify-between border-b border-line px-5 py-3">
          <h2 id="up-title" className="font-display text-lg font-bold">העלאת מסמך</h2>
          <button type="button" onClick={onClose} aria-label="סגירה" className="size-9 rounded-lg text-xl text-muted">×</button>
        </header>
        <div className="flex flex-col gap-3 overflow-y-auto p-5">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="up-file" className={label}>קובץ (PDF או תמונה, עד 20MB)</label>
            <input id="up-file" name="file" type="file" accept={DOCUMENT_ACCEPT} required
              onChange={(e) => onFile(e.target.files?.[0])}
              className="rounded-xl border border-dashed border-line bg-ground p-3 text-sm file:me-3 file:rounded-lg file:border-0 file:bg-teal file:px-3 file:py-1.5 file:font-bold file:text-white" />
          </div>
          <fieldset className="flex flex-col gap-1.5">
            <legend className={`${label} mb-1.5`}>סוג</legend>
            <div className="flex flex-wrap gap-2">
              {(Object.keys(DOCUMENT_KINDS) as DocumentKind[]).map((k) => (
                <label key={k} className={`flex h-9 cursor-pointer items-center rounded-full border px-3 text-sm ${
                  kind === k ? "border-teal bg-teal-tint font-bold text-teal-ink" : "border-line"}`}>
                  <input type="radio" name="kind" value={k} checked={kind === k} onChange={() => pickKind(k)} className="sr-only" />
                  {DOCUMENT_KINDS[k]}
                </label>
              ))}
            </div>
          </fieldset>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="up-title-in" className={label}>כותרת</label>
            <input id="up-title-in" value={title} onChange={(e) => setTitle(e.target.value)} required maxLength={200}
              placeholder="טיסה הלוך · TLV ← BUD" className={field} />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div className="flex flex-col gap-1.5">
              <label htmlFor="up-day" className={label}>תאריך</label>
              <select id="up-day" value={day} onChange={(e) => setDay(e.target.value)} className={field}>
                <option value="">ללא</option>
                {days.map((d) => {
                  const l = dayLabel(d);
                  return <option key={d} value={d}>{`${l.weekday} ${l.full}`}</option>;
                })}
              </select>
            </div>
            <div className="flex flex-col gap-1.5">
              <label htmlFor="up-item" className={label}>קשור לפריט בלו״ז</label>
              <select id="up-item" value={itemId} onChange={(e) => onItem(e.target.value)} className={field}>
                <option value="">ללא</option>
                {sortedItems.map((i) => <option key={i.id} value={i.id}>{itemLabel(i.id)}</option>)}
              </select>
            </div>
          </div>
          <label className="flex min-h-11 items-center gap-3">
            <input type="checkbox" name="offline" defaultChecked className="size-5 accent-teal" />
            <span>
              <span className="block font-medium">זמין אופליין</span>
              <span className="block text-xs text-muted">נשמר בשני הטלפונים, נפתח גם בלי קליטה</span>
            </span>
          </label>
          <label className="flex min-h-11 items-center gap-3">
            <input type="checkbox" checked={sensitive} onChange={(e) => setSensitive(e.target.checked)} className="size-5 accent-teal" />
            <span>
              <span className="block font-medium">מסמך רגיש</span>
              <span className="block text-xs text-muted">מוסתר עד שמאשרים הצגה</span>
            </span>
          </label>
        </div>
        {errors.length > 0 && (
          <ul role="alert" className="mx-5 mb-2 list-disc ps-5 text-sm text-[#8F3414]">
            {errors.map((e) => <li key={e}>{e}</li>)}
          </ul>
        )}
        <footer className="flex justify-end gap-2 border-t border-line px-5 py-3">
          <button type="button" onClick={onClose} className="h-11 rounded-xl px-4 text-muted">ביטול</button>
          <button type="submit" disabled={pending} className="h-11 rounded-xl bg-teal px-5 font-bold text-white disabled:opacity-60">
            {pending ? "מעלה…" : "העלאה"}
          </button>
        </footer>
      </form>
    </dialog>
  );
}
