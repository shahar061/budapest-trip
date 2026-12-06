"use client";

import { useActionState, useEffect, useState } from "react";
import { RATE_CURRENCIES } from "@trip/core";
import type { DestinationOption } from "@/lib/places/destinations";
import { createTrip, findDestinations, type SetupState } from "./actions";

const field = "h-12 rounded-xl border border-line bg-surface px-4";

export default function SetupPage() {
  const [state, action, pending] = useActionState<SetupState, FormData>(createTrip, {});
  const [query, setQuery] = useState("");
  const [options, setOptions] = useState<DestinationOption[]>([]);
  const [searching, setSearching] = useState(false);
  const [picked, setPicked] = useState<DestinationOption | null>(null);
  const [name, setName] = useState("");
  const [nameTouched, setNameTouched] = useState(false);
  const [timezone, setTimezone] = useState("");
  const [localCurrency, setLocalCurrency] = useState("");
  const [homeCurrency, setHomeCurrency] = useState("ILS");

  // Search as the user types, a moment after they stop.
  useEffect(() => {
    if (picked && query === picked.label) return;
    const q = query.trim();
    if (q.length < 2) return;
    let live = true;
    const id = setTimeout(async () => {
      setSearching(true);
      const found = await findDestinations(q).catch(() => []);
      if (live) {
        setOptions(found);
        setSearching(false);
      }
    }, 350);
    return () => {
      live = false;
      clearTimeout(id);
      setSearching(false);
    };
  }, [query, picked]);

  function pick(o: DestinationOption) {
    setPicked(o);
    setQuery(o.label);
    setOptions([]);
    setTimezone(o.timezone);
    setLocalCurrency(o.localCurrency);
    if (!nameTouched) setName(`טיול ל${o.destination}`);
  }

  const place = picked
    ? JSON.stringify({ destination: picked.destination, countryCode: picked.countryCode, lat: picked.lat, lng: picked.lng, bbox: picked.bbox })
    : "";

  return (
    <div className="entry-ground flex min-h-dvh items-center justify-center px-4 py-10">
    <main className="entry-panel flex w-full max-w-sm flex-col gap-6 p-7">
      <div className="flex flex-col gap-1">
        <h1 className="font-display text-3xl font-bold">יוצרים טיול</h1>
        <p className="text-muted">לאן נוסעים ומתי. אפשר לשנות אחר כך.</p>
      </div>
      <form action={action} className="flex flex-col gap-4">
        <div className="relative flex flex-col gap-1.5">
          <label htmlFor="destination" className="text-sm font-medium">יעד</label>
          <input id="destination" autoComplete="off" required value={query} placeholder="עיר, למשל רומא"
            role="combobox" aria-expanded={options.length > 0} aria-controls="destination-options"
            onChange={(e) => {
              setQuery(e.target.value);
              setPicked(null);
              if (e.target.value.trim().length < 2) setOptions([]);
            }} className={field} />
          <input type="hidden" name="place" value={place} />
          {searching && <span className="text-xs text-muted">מחפש…</span>}
          {options.length > 0 && (
            <ul id="destination-options" role="listbox"
              className="absolute inset-x-0 top-full z-10 mt-1 overflow-hidden rounded-xl border border-line bg-surface shadow-float">
              {options.map((o) => (
                <li key={`${o.lat},${o.lng}`} role="option" aria-selected={false}>
                  <button type="button" onClick={() => pick(o)} className="w-full px-4 py-3 text-start transition-colors hover:bg-teal-tint">
                    {o.label}
                  </button>
                </li>
              ))}
            </ul>
          )}
        </div>
        <div className="flex flex-col gap-1.5">
          <label htmlFor="name" className="text-sm font-medium">שם הטיול</label>
          <input id="name" name="name" required value={name}
            onChange={(e) => { setName(e.target.value); setNameTouched(true); }} className={field} />
        </div>
        <div className="grid grid-cols-2 gap-3">
          <div className="flex flex-col gap-1.5">
            <label htmlFor="start" className="text-sm font-medium">יציאה</label>
            <input id="start" name="start" type="date" required className={field} />
          </div>
          <div className="flex flex-col gap-1.5">
            <label htmlFor="end" className="text-sm font-medium">חזרה</label>
            <input id="end" name="end" type="date" required className={field} />
          </div>
        </div>
        {picked && (
          <fieldset className="flex flex-col gap-3 rounded-xl border border-line p-3">
            <legend className="px-1 text-sm font-medium">הגדרות היעד</legend>
            <div className="flex flex-col gap-1.5">
              <label htmlFor="timezone" className="text-xs text-muted">אזור זמן</label>
              <input id="timezone" name="timezone" required dir="ltr" value={timezone}
                onChange={(e) => setTimezone(e.target.value)} className={`${field} h-10 text-left`} />
            </div>
            <div className="grid grid-cols-2 gap-3">
              <div className="flex flex-col gap-1.5">
                <label htmlFor="localCurrency" className="text-xs text-muted">מטבע מקומי</label>
                <input id="localCurrency" name="localCurrency" required dir="ltr" maxLength={3} placeholder="EUR"
                  value={localCurrency} onChange={(e) => setLocalCurrency(e.target.value.toUpperCase())}
                  className={`${field} h-10 text-left uppercase`} />
              </div>
              <div className="flex flex-col gap-1.5">
                <label htmlFor="homeCurrency" className="text-xs text-muted">מטבע הבית</label>
                <input id="homeCurrency" name="homeCurrency" required dir="ltr" maxLength={3}
                  value={homeCurrency} onChange={(e) => setHomeCurrency(e.target.value.toUpperCase())}
                  className={`${field} h-10 text-left uppercase`} />
              </div>
            </div>
            {!picked.localCurrency && (
              <span className="text-xs text-muted">לא זיהינו את המטבע המקומי. הקלידו קוד בן 3 אותיות (למשל USD).</span>
            )}
            {/^[A-Z]{3}$/.test(localCurrency) && !RATE_CURRENCIES.includes(localCurrency) && (
              <span className="text-xs text-muted">אין שערי המרה ל-{localCurrency}: הוצאות במטבע הזה לא יומרו למטבע הבית.</span>
            )}
          </fieldset>
        )}
        <div className="flex flex-col gap-1.5">
          <label htmlFor="partner" className="text-sm font-medium">מייל של מי שמצטרף/ת</label>
          <input id="partner" name="partner" type="email" dir="ltr" className={`${field} text-left`} />
          <span className="text-xs text-muted">יצטרפו לטיול ברגע שייכנסו עם המייל הזה.</span>
        </div>
        {state.message && <p role="alert" className="text-sm text-[#8F3414]">{state.message}</p>}
        <button type="submit" disabled={pending || !picked} className="btn btn-primary h-12">
          {pending ? "יוצר…" : "יצירת הטיול"}
        </button>
      </form>
    </main>
    </div>
  );
}
