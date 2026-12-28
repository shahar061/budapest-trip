"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useEffect, useRef, useState } from "react";
import { DOCUMENT_ACCEPT, DOCUMENT_KINDS, newDocumentSchema, type DocumentKind } from "@trip/core";
import { useDocuments } from "@/lib/documents/store";
import { useTripData } from "@/lib/trip-data";
import { useStays } from "@/lib/stays/store";

const field = "h-11 rounded-xl border border-line bg-surface px-3";
const label = "text-sm font-medium";

const KIND_FROM_NAME: [RegExp, DocumentKind][] = [
  [/board|flight|טיסה|wizz|elal|el al|ryanair/i, "flight"],
  [/hotel|booking|airbnb|מלון|הזמנה/i, "lodging"],
  [/insur|ביטוח|polic/i, "insurance"],
  [/passport|דרכון/i, "passport"],
  [/ticket|כרטיס/i, "ticket"],
];

/** Fields the form opens with when it is opened from a hotel card. */
export type UploadPreset = { stayId: string; title: string; day: string };

/** Upload form. The file goes from the browser straight to Storage, so the 4.5 MB function limit does not apply. */
export function UploadDialog({ open, onClose, preset }: { open: boolean; onClose: () => void; preset?: UploadPreset | null }) {
  const t = useTranslations("documents");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const f = useFormat();
  const { upload } = useDocuments();
  const { days, items, placeById } = useTripData();
  const hotels = useStays().stays.filter((s) => s.kind === "hotel");
  const ref = useRef<HTMLDialogElement>(null);
  const formRef = useRef<HTMLFormElement>(null);
  const [kind, setKind] = useState<DocumentKind>("other");
  const [title, setTitle] = useState("");
  const [day, setDay] = useState("");
  const [itemId, setItemId] = useState("");
  const [stayId, setStayId] = useState("");
  const [sensitive, setSensitive] = useState(false);
  const [errors, setErrors] = useState<string[]>([]);
  const [pending, setPending] = useState(false);

  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) d.showModal();
    if (!open && d.open) d.close();
  }, [open]);

  // Opened from a hotel card: a lodging document for that hotel. Set while rendering, when the preset changes.
  const [seenPreset, setSeenPreset] = useState<UploadPreset | null | undefined>(null);
  if (open && preset && preset !== seenPreset) {
    setSeenPreset(preset);
    setKind("lodging");
    setSensitive(false);
    setTitle(preset.title);
    setDay(preset.day);
    setStayId(preset.stayId);
  }

  function reset() {
    formRef.current?.reset();
    setKind("other");
    setTitle("");
    setDay("");
    setItemId("");
    setStayId("");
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
      setErrors([t("chooseFile")]);
      return;
    }
    if (file.type && file.type !== "application/pdf" && !file.type.startsWith("image/")) {
      setErrors([t("fileType")]);
      return;
    }
    const parsed = newDocumentSchema.safeParse({
      kind,
      title,
      relevantOn: day || undefined,
      itineraryItemId: itemId || undefined,
      stayId: (kind === "lodging" && stayId) || undefined,
      isSensitive: sensitive,
      availableOffline: fd.get("offline") === "on",
    });
    if (!parsed.success) {
      setErrors([tc("invalid", { field: t("titleField") })]);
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
    const name = i.title ?? (i.place_id ? placeById.get(i.place_id)?.name : null) ?? t("item");
    return `${f.shortDay(i.day)} · ${i.start_time ? `${i.start_time.slice(0, 5)} · ` : ""}${name}`;
  };
  const sortedItems = items.slice().sort((a, b) => a.day.localeCompare(b.day) || a.sort_order - b.sort_order);

  return (
    <dialog ref={ref} onClose={onClose} aria-labelledby="up-title"
      className="m-auto w-[min(100%-2rem,480px)] rounded-2xl bg-surface p-0 text-ink backdrop:bg-ink/40">
      <form ref={formRef} onSubmit={submit} className="flex max-h-[90dvh] flex-col">
        <header className="flex items-center justify-between border-b border-line px-5 py-3">
          <h2 id="up-title" className="font-display text-lg font-bold">{t("upload")}</h2>
          <button type="button" onClick={onClose} aria-label={tc("close")} className="btn btn-ghost size-9 rounded-lg text-xl">×</button>
        </header>
        <div className="flex flex-col gap-3 overflow-y-auto p-5">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="up-file" className={label}>{t("file")}</label>
            <input id="up-file" name="file" type="file" accept={DOCUMENT_ACCEPT} required
              onChange={(e) => onFile(e.target.files?.[0])}
              className="rounded-xl border border-dashed border-line bg-ground p-3 text-sm file:me-3 file:rounded-lg file:border-0 file:bg-accent file:px-3 file:py-1.5 file:font-bold file:text-white" />
          </div>
          <fieldset className="flex flex-col gap-1.5">
            <legend className={`${label} mb-1.5`}>{t("kind")}</legend>
            <div className="flex flex-wrap gap-2">
              {(Object.keys(DOCUMENT_KINDS) as DocumentKind[]).map((k) => (
                <label key={k} className={`flex h-9 cursor-pointer items-center rounded-full border px-3 text-sm ${
                  kind === k ? "border-accent bg-accent-tint font-bold text-accent-ink" : "border-line"}`}>
                  <input type="radio" name="kind" value={k} checked={kind === k} onChange={() => pickKind(k)} className="sr-only" />
                  {tl(`docKind.${k}`)}
                </label>
              ))}
            </div>
          </fieldset>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="up-title-in" className={label}>{t("titleField")}</label>
            <input id="up-title-in" value={title} onChange={(e) => setTitle(e.target.value)} required maxLength={200}
              placeholder={t("titleExample")} className={field} />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div className="flex flex-col gap-1.5">
              <label htmlFor="up-day" className={label}>{t("date")}</label>
              <select id="up-day" value={day} onChange={(e) => setDay(e.target.value)} className={field}>
                <option value="">{tc("none")}</option>
                {days.map((d) => <option key={d} value={d}>{f.shortDay(d)}</option>)}
              </select>
            </div>
            <div className="flex flex-col gap-1.5">
              <label htmlFor="up-item" className={label}>{t("linkedItem")}</label>
              <select id="up-item" value={itemId} onChange={(e) => onItem(e.target.value)} className={field}>
                <option value="">{tc("none")}</option>
                {sortedItems.map((i) => <option key={i.id} value={i.id}>{itemLabel(i.id)}</option>)}
              </select>
            </div>
          </div>
          {kind === "lodging" && hotels.length > 0 && (
            <div className="flex flex-col gap-1.5">
              <label htmlFor="up-stay" className={label}>{t("hotel")}</label>
              <select id="up-stay" value={stayId} onChange={(e) => {
                setStayId(e.target.value);
                const h = hotels.find((x) => x.id === e.target.value);
                if (h && !day) setDay(h.check_in);
              }} className={field}>
                <option value="">{tc("none")}</option>
                {hotels.map((h) => <option key={h.id} value={h.id}>{h.name}</option>)}
              </select>
            </div>
          )}
          <label className="flex min-h-11 items-center gap-3">
            <input type="checkbox" name="offline" defaultChecked className="size-5 accent-accent" />
            <span>
              <span className="block font-medium">{t("offline")}</span>
              <span className="block text-xs text-muted">{t("offlineHint")}</span>
            </span>
          </label>
          <label className="flex min-h-11 items-center gap-3">
            <input type="checkbox" checked={sensitive} onChange={(e) => setSensitive(e.target.checked)} className="size-5 accent-accent" />
            <span>
              <span className="block font-medium">{t("sensitive")}</span>
              <span className="block text-xs text-muted">{t("sensitiveHint")}</span>
            </span>
          </label>
        </div>
        {errors.length > 0 && (
          <ul role="alert" className="mx-5 mb-2 list-disc ps-5 text-sm text-[#8F3414]">
            {errors.map((e) => <li key={e}>{e}</li>)}
          </ul>
        )}
        <footer className="flex justify-end gap-2 border-t border-line px-5 py-3">
          <button type="button" onClick={onClose} className="btn btn-ghost h-11 px-4">{tc("cancel")}</button>
          <button type="submit" disabled={pending} className="btn btn-primary h-11 px-5">
            {pending ? t("uploading") : t("uploadButton")}
          </button>
        </footer>
      </form>
    </dialog>
  );
}
