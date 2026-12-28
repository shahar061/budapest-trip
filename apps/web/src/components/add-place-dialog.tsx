"use client";

import { useTranslations } from "next-intl";
import { useEffect, useRef, useState } from "react";
import { Select } from "@/components/pick-menu";
import { newPlaceSchema, placeCategorySchema, type PlaceCategory } from "@trip/core";
import { TripMapLazy } from "@/components/trip-map-lazy";
import type { LatLng } from "@/components/trip-map";
import { useTripData } from "@/lib/trip-data";

const field = "h-11 rounded-xl border border-line bg-surface px-3";
const label = "text-sm font-medium";

const opt = (v: FormDataEntryValue | null) => {
  const s = String(v ?? "").trim();
  return s === "" ? undefined : s;
};

/** Modal form for adding a place by hand; the location is picked by clicking the small map. */
export function AddPlaceDialog({ open, onClose }: { open: boolean; onClose: () => void }) {
  const t = useTranslations("addPlace");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const { addPlace } = useTripData();
  const ref = useRef<HTMLDialogElement>(null);
  const [loc, setLoc] = useState<LatLng | null>(null);
  const [errors, setErrors] = useState<string[]>([]);
  const [pending, setPending] = useState(false);

  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) d.showModal();
    if (!open && d.open) d.close();
  }, [open]);

  async function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    const fd = new FormData(form);
    const parsed = newPlaceSchema.safeParse({
      name: String(fd.get("name") ?? ""),
      category: fd.get("category") as PlaceCategory,
      address: opt(fd.get("address")),
      url: opt(fd.get("url")),
      openingHours: opt(fd.get("openingHours")),
      price: opt(fd.get("price")),
      notes: opt(fd.get("notes")),
      lat: loc?.lat,
      lng: loc?.lng,
    });
    if (!parsed.success) {
      const names: Record<string, string> = { name: t("name"), url: t("link"), category: t("category") };
      setErrors(parsed.error.issues.map((i) => tc("invalid", { field: names[String(i.path[0])] ?? String(i.path[0]) })));
      return;
    }
    setErrors([]);
    setPending(true);
    const place = await addPlace(parsed.data);
    setPending(false);
    if (place) {
      form.reset();
      setLoc(null);
      onClose();
    }
  }

  return (
    <dialog ref={ref} onClose={onClose} aria-labelledby="add-place-title"
      className="m-auto w-[min(100%-2rem,720px)] rounded-2xl bg-surface p-0 text-ink backdrop:bg-ink/40">
      <form onSubmit={submit} className="flex max-h-[90dvh] flex-col">
        <header className="flex items-center justify-between border-b border-line px-5 py-3">
          <h2 id="add-place-title" className="font-display text-lg font-bold">{t("title")}</h2>
          <button type="button" onClick={onClose} aria-label={tc("close")} className="btn btn-ghost size-9 rounded-lg text-xl">×</button>
        </header>
        <div className="grid gap-4 overflow-y-auto p-5 md:grid-cols-2">
          <div className="flex flex-col gap-3">
            <div className="flex flex-col gap-1.5">
              <label htmlFor="ap-name" className={label}>{t("name")}</label>
              <input id="ap-name" name="name" required maxLength={200} className={field} />
            </div>
            <div className="flex flex-col gap-1.5">
              <label htmlFor="ap-category" className={label}>{t("category")}</label>
              <Select id="ap-category" name="category" defaultValue="food" className={field}
                options={placeCategorySchema.options.map((c) => ({ value: c, label: tl(`category.${c}`) }))} />
            </div>
            <div className="flex flex-col gap-1.5">
              <label htmlFor="ap-address" className={label}>{t("address")}</label>
              <input id="ap-address" name="address" maxLength={300} className={field} />
            </div>
            <div className="flex flex-col gap-1.5">
              <label htmlFor="ap-url" className={label}>{t("link")}</label>
              <input id="ap-url" name="url" type="url" dir="ltr" placeholder="https://" className={`${field} text-left`} />
            </div>
            <div className="grid grid-cols-2 gap-3">
              <div className="flex flex-col gap-1.5">
                <label htmlFor="ap-hours" className={label}>{t("hours")}</label>
                <input id="ap-hours" name="openingHours" maxLength={300} placeholder="10:00–22:00" className={field} />
              </div>
              <div className="flex flex-col gap-1.5">
                <label htmlFor="ap-price" className={label}>{t("price")}</label>
                <input id="ap-price" name="price" maxLength={100} placeholder="6,000 Ft" className={field} />
              </div>
            </div>
            <div className="flex flex-col gap-1.5">
              <label htmlFor="ap-notes" className={label}>{t("notes")}</label>
              <textarea id="ap-notes" name="notes" maxLength={2000} rows={3} className="rounded-xl border border-line bg-surface p-3" />
            </div>
          </div>
          <div className="flex flex-col gap-1.5">
            <span className={label}>{t("location")}</span>
            <div className="h-64 overflow-hidden rounded-xl border border-line md:h-full md:min-h-72">
              {open && <TripMapLazy pick={{ value: loc, onPick: setLoc }} />}
            </div>
            <span className="text-xs text-muted tabular-nums">
              {loc ? t("dragPin", { point: `${loc.lat.toFixed(5)}, ${loc.lng.toFixed(5)}` }) : t("tapMap")}
            </span>
          </div>
        </div>
        {errors.length > 0 && (
          <ul role="alert" className="mx-5 mb-2 list-disc ps-5 text-sm text-[#8F3414]">
            {errors.map((e) => <li key={e}>{e}</li>)}
          </ul>
        )}
        <footer className="flex justify-end gap-2 border-t border-line px-5 py-3">
          <button type="button" onClick={onClose} className="btn btn-ghost h-11 px-4">{tc("cancel")}</button>
          <button type="submit" disabled={pending} className="btn btn-primary h-11 px-5">
            {pending ? tc("saving") : t("submit")}
          </button>
        </footer>
      </form>
    </dialog>
  );
}
