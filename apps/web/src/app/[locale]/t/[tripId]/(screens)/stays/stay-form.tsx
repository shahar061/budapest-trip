"use client";

import { useEffect, useRef, useState } from "react";
import {
  RATE_CURRENCIES, STAY_PAYMENTS, STAY_PROVIDERS, addDays, isShortMapsLink, isWebLink, newStaySchema, nightsBetween, parseMapsLink,
  type NewStay, type Stay, type StayPayment,
} from "@trip/core";
import { TripMapLazy } from "@/components/trip-map-lazy";
import type { LatLng } from "@/components/trip-map";
import { useTripData } from "@/lib/trip-data";
import { useStays } from "@/lib/stays/store";

const field = "h-11 w-full rounded-xl border border-line bg-surface px-3";
const label = "text-sm font-medium";

/** What the form opens with: an existing hotel to edit, or a few fields to start a new one from. */
export type StayDraft = {
  stay?: Stay;
  name?: string;
  checkIn?: string;
  checkOut?: string;
  stopIndex?: number | null;
  notes?: string;
};

type Hit = { name: string; address: string | null; lat: number; lng: number };

const opt = (v: string) => {
  const s = v.trim();
  return s === "" ? undefined : s;
};

/** Add or edit a hotel. `onSaved` gets the saved row (e.g. to delete the old schedule item it replaces). */
export function StayForm({ draft, onClose, onSaved }: { draft: StayDraft | null; onClose: () => void; onSaved?: (stay: Stay) => void }) {
  const ref = useRef<HTMLDialogElement>(null);
  const open = draft !== null;

  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) d.showModal();
    if (!open && d.open) d.close();
  }, [open]);

  return (
    <dialog ref={ref} onClose={onClose} aria-labelledby="stay-form-title"
      className="m-auto w-[min(100%-2rem,760px)] rounded-2xl bg-surface p-0 text-ink backdrop:bg-ink/40">
      {/* Keyed so each opening starts from its own draft. */}
      {draft && <FormBody key={draft.stay?.id ?? `new:${draft.checkIn ?? ""}:${draft.name ?? ""}`} draft={draft} onClose={onClose} onSaved={onSaved} />}
    </dialog>
  );
}

function FormBody({ draft, onClose, onSaved }: { draft: StayDraft; onClose: () => void; onSaved?: (stay: Stay) => void }) {
  const { tripId, days, destination } = useTripData();
  const { add, update } = useStays();
  const s = draft.stay;
  const stops = destination.stops;
  const first = days[0];
  const last = days[days.length - 1];

  const [name, setName] = useState(s?.name ?? (draft.stay ? "" : draft.name) ?? "");
  const [stopIndex, setStopIndex] = useState<number | null>(s ? s.stop_index : (draft.stay ? null : draft.stopIndex) ?? (stops.length > 1 ? null : 0));
  const [address, setAddress] = useState(s?.address ?? "");
  const [loc, setLoc] = useState<LatLng | null>(s?.lat != null && s?.lng != null ? { lat: s.lat, lng: s.lng } : null);
  const [checkIn, setCheckIn] = useState(s?.check_in ?? (draft.stay ? "" : draft.checkIn) ?? first);
  const [checkOut, setCheckOut] = useState(s?.check_out ?? (draft.stay ? "" : draft.checkOut) ?? addDays(checkIn || first, 1));
  const [price, setPrice] = useState(s?.price != null ? String(s.price) : "");
  const [currency, setCurrency] = useState(s?.currency ?? destination.localCurrency);
  const [payment, setPayment] = useState<StayPayment>(s?.payment ?? "paid");
  const [hits, setHits] = useState<Hit[] | null>(null);
  const [searching, setSearching] = useState<null | "name" | "address" | "link">(null);
  const [link, setLink] = useState("");
  const [searchError, setSearchError] = useState<string | null>(null);
  const [showMap, setShowMap] = useState(false);
  const [errors, setErrors] = useState<string[]>([]);
  const [pending, setPending] = useState(false);

  const currencies = [...new Set([destination.localCurrency, destination.homeCurrency, "EUR", "USD", "GBP", ...RATE_CURRENCIES, ...(s?.currency ? [s.currency] : [])])];
  const nights = checkIn && checkOut && checkOut > checkIn ? nightsBetween(checkIn, checkOut) : 0;

  async function search(by: "name" | "address") {
    const q = (by === "name" ? name : address).trim();
    if (q.length < 2) return;
    // A map link pasted into the name box: take its point instead of searching.
    if (by === "name" && isWebLink(q)) {
      setName("");
      return fromLink(q);
    }
    setSearching(by);
    setSearchError(null);
    try {
      const url = new URL(`/api/trips/${tripId}/places/search`, location.origin);
      url.searchParams.set("q", q);
      url.searchParams.set("by", by);
      if (stopIndex != null) url.searchParams.set("stop", String(stopIndex));
      const res = await fetch(url);
      const body = (await res.json()) as { results?: Hit[]; error?: string };
      if (!res.ok) throw new Error(body.error ?? "החיפוש נכשל.");
      setHits(body.results ?? []);
    } catch (e) {
      setSearchError((e as Error).message || "החיפוש נכשל.");
      setHits(null);
    } finally {
      setSearching(null);
    }
  }

  /** Pin from a Google Maps link: read in the browser, or expanded on the server for short share links. */
  async function fromLink(raw: string) {
    const v = raw.trim();
    if (!v) return;
    setSearchError(null);
    let point = parseMapsLink(v);
    if (!point && isShortMapsLink(v)) {
      setSearching("link");
      try {
        const url = new URL(`/api/trips/${tripId}/places/resolve`, location.origin);
        url.searchParams.set("url", v);
        const res = await fetch(url);
        const body = (await res.json()) as { point?: typeof point; error?: string };
        if (!res.ok || !body.point) throw new Error(body.error ?? "לא מצאנו מיקום בקישור.");
        point = body.point;
      } catch (e) {
        setSearchError((e as Error).message);
        return;
      } finally {
        setSearching(null);
      }
    }
    if (!point) {
      setSearchError("לא מצאנו מיקום בקישור. פתחו את המקום ב־Google Maps והעתיקו את הקישור.");
      return;
    }
    setLoc({ lat: point.lat, lng: point.lng });
    if (point.name && !name.trim()) setName(point.name);
    setLink("");
    setHits(null);
  }

  function pick(h: Hit) {
    if (!name.trim()) setName(h.name);
    setAddress(h.address ?? "");
    setLoc({ lat: h.lat, lng: h.lng });
    setHits(null);
  }

  function onCheckIn(v: string) {
    setCheckIn(v);
    if (v && (!checkOut || checkOut <= v)) setCheckOut(addDays(v, 1));
  }

  async function submit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const fd = new FormData(e.currentTarget);
    const str = (k: string) => String(fd.get(k) ?? "");
    const priceNum = price.trim() === "" ? undefined : Number(price.replace(/,/g, ""));
    const input: NewStay = {
      kind: "hotel",
      name: name.trim(),
      stopIndex,
      address: opt(address),
      lat: loc?.lat,
      lng: loc?.lng,
      checkIn,
      checkOut,
      checkInTime: opt(str("checkInTime")),
      checkOutTime: opt(str("checkOutTime")),
      confirmation: opt(str("confirmation")),
      provider: opt(str("provider")),
      url: opt(str("url")),
      phone: opt(str("phone")),
      price: priceNum,
      currency: priceNum === undefined ? undefined : currency,
      payment: priceNum === undefined ? undefined : payment,
      freeCancelUntil: opt(str("freeCancelUntil")),
      notes: opt(str("notes")),
    };
    const parsed = newStaySchema.safeParse(input);
    if (!parsed.success) {
      const names: Record<string, string> = {
        name: "שם", checkIn: "צ׳ק-אין", checkOut: "צ׳ק-אאוט", url: "קישור", price: "מחיר", currency: "מטבע",
      };
      setErrors([...new Set(parsed.error.issues.map((i) => {
        const k = String(i.path[0]);
        if (k === "checkOut" && checkOut && checkOut <= checkIn) return "צ׳ק-אאוט צריך להיות אחרי הצ׳ק-אין";
        return `${names[k] ?? k}: ערך לא תקין`;
      }))]);
      return;
    }
    setErrors([]);
    setPending(true);
    let saved: Stay | null = null;
    if (s) {
      if (await update(s.id, parsed.data)) saved = { ...s, ...rowFields(parsed.data) };
    } else {
      saved = await add(parsed.data);
    }
    setPending(false);
    if (saved) {
      onSaved?.(saved);
      onClose();
    }
  }

  return (
    <form onSubmit={submit} className="flex max-h-[90dvh] flex-col">
      <header className="flex items-center justify-between border-b border-line px-5 py-3">
        <h2 id="stay-form-title" className="font-display text-lg font-bold">{s ? "עריכת מלון" : "הוספת מלון"}</h2>
        <button type="button" onClick={onClose} aria-label="סגירה" className="btn btn-ghost size-9 rounded-lg text-xl">×</button>
      </header>

      <div className="flex flex-col gap-4 overflow-y-auto p-5">
        <div className="grid gap-3 md:grid-cols-[1fr_200px]">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-name" className={label}>שם המלון</label>
            <div className="flex gap-2">
              <input id="st-name" value={name} onChange={(e) => setName(e.target.value)} required maxLength={200}
                onKeyDown={(e) => { if (e.key === "Enter") { e.preventDefault(); search("name"); } }}
                placeholder="למשל: Premier Inn London City" className={`${field} min-w-0 flex-1`} />
              <button type="button" onClick={() => search("name")} disabled={!!searching || name.trim().length < 2} className="btn btn-outline h-11 shrink-0 px-3 text-sm">
                {searching === "name" ? "מחפש…" : "חיפוש"}
              </button>
            </div>
          </div>
          {stops.length > 1 && (
            <div className="flex flex-col gap-1.5">
              <label htmlFor="st-city" className={label}>עיר</label>
              <select id="st-city" value={stopIndex ?? ""} onChange={(e) => setStopIndex(e.target.value === "" ? null : Number(e.target.value))} className={field}>
                <option value="">לא ידוע</option>
                {stops.map((c, i) => <option key={i} value={i}>{c.destination}</option>)}
              </select>
            </div>
          )}
        </div>

        <div className="flex flex-col gap-1.5">
          <label htmlFor="st-address" className={label}>כתובת</label>
          <div className="flex gap-2">
            <input id="st-address" value={address} onChange={(e) => setAddress(e.target.value)} maxLength={300} dir="auto"
              onKeyDown={(e) => { if (e.key === "Enter") { e.preventDefault(); search("address"); } }}
              placeholder="כמו באישור ההזמנה" className={`${field} min-w-0 flex-1`} />
            <button type="button" onClick={() => search("address")} disabled={!!searching || address.trim().length < 4} className="btn btn-outline h-11 shrink-0 px-3 text-sm">
              {searching === "address" ? "מחפש…" : "חיפוש כתובת"}
            </button>
          </div>
          <div className="flex gap-2">
            <label htmlFor="st-link" className="sr-only">קישור מ־Google Maps</label>
            <input id="st-link" value={link} onChange={(e) => setLink(e.target.value)} dir="ltr" inputMode="url"
              onPaste={(e) => { const t = e.clipboardData.getData("text"); if (t) { e.preventDefault(); setLink(t); fromLink(t); } }}
              onKeyDown={(e) => { if (e.key === "Enter") { e.preventDefault(); fromLink(link); } }}
              placeholder="או הדביקו קישור מ־Google Maps" className={`${field} min-w-0 flex-1 text-left`} />
            <button type="button" onClick={() => fromLink(link)} disabled={!!searching || !link.trim()} className="btn btn-outline h-11 shrink-0 px-3 text-sm">
              {searching === "link" ? "פותח…" : "מיקום מהקישור"}
            </button>
          </div>
          {searchError && <p role="alert" className="text-sm text-[#8F3414]">{searchError}</p>}
          {hits && (
            <ul aria-label="תוצאות חיפוש" className="flex flex-col gap-1 rounded-xl border border-line p-1">
              {hits.length === 0 && <li className="p-2 text-sm text-muted">לא נמצא. נסו את הכתובת מאישור ההזמנה, הדביקו קישור מ־Google Maps, או סמנו על המפה.</li>}
              {hits.map((h) => (
                <li key={`${h.lat},${h.lng}`}>
                  <button type="button" onClick={() => pick(h)} className="w-full rounded-lg p-2 text-start hover:bg-teal-tint">
                    <span className="block font-medium" dir="auto">{h.name}</span>
                    {h.address && <span className="block text-xs text-muted" dir="auto">{h.address}</span>}
                  </button>
                </li>
              ))}
            </ul>
          )}
          <div className="flex flex-wrap items-center gap-3 text-xs text-muted">
            <span className="tabular-nums">{loc ? `מסומן במפה · ${loc.lat.toFixed(4)}, ${loc.lng.toFixed(4)}` : "לא מסומן במפה"}</span>
            <button type="button" onClick={() => setShowMap((v) => !v)} className="link-action px-1 py-0.5 text-xs">
              {showMap ? "הסתרת המפה" : loc ? "תיקון על המפה" : "סימון על המפה"}
            </button>
            {loc && <button type="button" onClick={() => setLoc(null)} className="link-action px-1 py-0.5 text-xs">ניקוי</button>}
          </div>
          {showMap && (
            <div className="h-64 overflow-hidden rounded-xl border border-line">
              <TripMapLazy pick={{ value: loc, onPick: setLoc }} />
            </div>
          )}
        </div>

        <fieldset className="grid grid-cols-2 gap-3 md:grid-cols-4">
          <legend className="sr-only">תאריכים ושעות</legend>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-in" className={label}>צ׳ק-אין</label>
            <input id="st-in" type="date" required value={checkIn} min={addDays(first, -7)} max={last} onChange={(e) => onCheckIn(e.target.value)} className={field} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-in-time" className={label}>משעה</label>
            <input id="st-in-time" name="checkInTime" type="time" defaultValue={s?.check_in_time?.slice(0, 5) ?? ""} className={`${field} tabular-nums`} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-out" className={label}>צ׳ק-אאוט</label>
            <input id="st-out" type="date" required value={checkOut} min={checkIn ? addDays(checkIn, 1) : first} max={addDays(last, 7)} onChange={(e) => setCheckOut(e.target.value)} className={field} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-out-time" className={label}>עד שעה</label>
            <input id="st-out-time" name="checkOutTime" type="time" defaultValue={s?.check_out_time?.slice(0, 5) ?? ""} className={`${field} tabular-nums`} />
          </div>
          <p className="col-span-full -mt-1 text-xs text-muted">{nights > 0 ? `${nights} לילות` : "בחרו תאריכים"}</p>
        </fieldset>

        <div className="grid gap-3 md:grid-cols-3">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-conf" className={label}>מספר אישור</label>
            <input id="st-conf" name="confirmation" defaultValue={s?.confirmation ?? ""} maxLength={100} dir="ltr" className={`${field} text-left`} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-provider" className={label}>הוזמן דרך</label>
            <input id="st-provider" name="provider" list="st-providers" defaultValue={s?.provider ?? ""} maxLength={60} className={field} />
            <datalist id="st-providers">{STAY_PROVIDERS.map((p) => <option key={p} value={p} />)}</datalist>
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-phone" className={label}>טלפון</label>
            <input id="st-phone" name="phone" type="tel" defaultValue={s?.phone ?? ""} maxLength={40} dir="ltr" className={`${field} text-left`} />
          </div>
        </div>

        <div className="flex flex-col gap-1.5">
          <label htmlFor="st-url" className={label}>קישור להזמנה</label>
          <input id="st-url" name="url" type="url" defaultValue={s?.url ?? ""} dir="ltr" placeholder="https://" className={`${field} text-left`} />
        </div>

        <div className="grid gap-3 md:grid-cols-[1fr_120px_1.4fr]">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-price" className={label}>מחיר כולל</label>
            <input id="st-price" inputMode="decimal" value={price} onChange={(e) => setPrice(e.target.value)} dir="ltr" className={`${field} text-left tabular-nums`} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-currency" className={label}>מטבע</label>
            <select id="st-currency" value={currency} onChange={(e) => setCurrency(e.target.value)} className={field}>
              {currencies.map((c) => <option key={c} value={c}>{c}</option>)}
            </select>
          </div>
          <fieldset className="flex flex-col gap-1.5">
            <legend className={`${label} mb-1.5`}>תשלום</legend>
            <div className="flex gap-2">
              {(Object.keys(STAY_PAYMENTS) as StayPayment[]).map((p) => (
                <label key={p} className={`flex h-11 flex-1 cursor-pointer items-center justify-center rounded-xl border px-3 text-sm ${
                  payment === p ? "border-teal bg-teal-tint font-bold text-teal-ink" : "border-line"}`}>
                  <input type="radio" name="payment" value={p} checked={payment === p} onChange={() => setPayment(p)} className="sr-only" />
                  {STAY_PAYMENTS[p]}
                </label>
              ))}
            </div>
          </fieldset>
          <p className="col-span-full -mt-1 text-xs text-muted">
            {payment === "paid" ? "מחיר ששולם נכנס אוטומטית להוצאות, כהוצאה משותפת." : "ייכנס להוצאות כשתסמנו ששולם."}
          </p>
        </div>

        <div className="grid gap-3 md:grid-cols-[200px_1fr]">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-cancel" className={label}>ביטול חינם עד</label>
            <input id="st-cancel" name="freeCancelUntil" type="date" defaultValue={s?.free_cancel_until ?? ""} className={field} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="st-notes" className={label}>הערות</label>
            <textarea id="st-notes" name="notes" maxLength={2000} rows={2} defaultValue={s?.notes ?? (draft.stay ? "" : draft.notes) ?? ""}
              placeholder="קוד לכספת, ארוחת בוקר, חניה…" className="rounded-xl border border-line bg-surface p-3" />
          </div>
        </div>
      </div>

      {errors.length > 0 && (
        <ul role="alert" className="mx-5 mb-2 list-disc ps-5 text-sm text-[#8F3414]">
          {errors.map((e) => <li key={e}>{e}</li>)}
        </ul>
      )}
      <footer className="flex justify-end gap-2 border-t border-line px-5 py-3">
        <button type="button" onClick={onClose} className="btn btn-ghost h-11 px-4">ביטול</button>
        <button type="submit" disabled={pending} className="btn btn-primary h-11 px-5">
          {pending ? "שומר…" : s ? "שמירה" : "הוספה"}
        </button>
      </footer>
    </form>
  );
}

/** The row fields an edit changed, for handing the updated hotel to `onSaved`. */
function rowFields(i: NewStay): Partial<Stay> {
  return {
    name: i.name, stop_index: i.stopIndex, address: i.address ?? null, lat: i.lat ?? null, lng: i.lng ?? null,
    check_in: i.checkIn, check_out: i.checkOut, check_in_time: i.checkInTime ?? null, check_out_time: i.checkOutTime ?? null,
    confirmation: i.confirmation ?? null, provider: i.provider ?? null, url: i.url ?? null, phone: i.phone ?? null,
    price: i.price ?? null, currency: i.price === undefined ? null : (i.currency ?? null), payment: i.payment ?? null,
    free_cancel_until: i.freeCancelUntil ?? null, notes: i.notes ?? null,
  };
}
