"use client";

import { useActionState, useEffect, useState } from "react";
import { RATE_CURRENCIES } from "@trip/core";
import { findDestinations } from "@/app/setup/actions";
import type { DestinationOption } from "@/lib/places/destinations";
import { daysBetween, type TripFormState } from "@/lib/trip-form";

const field = "h-12 rounded-xl border border-line bg-surface px-4";

export type TripFormInitial = {
  name: string;
  start: string;
  end: string;
  destination: DestinationOption;
  homeCurrency: string;
};

function addDays(iso: string, n: number): string {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
}

/**
 * The trip's setup fields: destination, name, dates, destination settings and a companion's email.
 * Without `initial` it creates a trip (/setup). With it, it edits one: fields start filled, and when
 * the dates move it offers to move the day plan along and says what lands outside the new dates.
 */
export function TripForm({
  action: submit,
  initial,
  planDays = [],
  homeCurrencyLocked = false,
}: {
  action: (prev: TripFormState, formData: FormData) => Promise<TripFormState>;
  initial?: TripFormInitial;
  /** Edit only: the day of every itinerary item, to preview what new dates do to the plan. */
  planDays?: string[];
  /** Edit only: the trip has expenses, which store rates to the home currency. */
  homeCurrencyLocked?: boolean;
}) {
  const editing = !!initial;
  const [state, action, pending] = useActionState<TripFormState, FormData>(submit, {});
  const [query, setQuery] = useState(initial?.destination.label ?? "");
  const [options, setOptions] = useState<DestinationOption[]>([]);
  const [searching, setSearching] = useState(false);
  const [picked, setPicked] = useState<DestinationOption | null>(initial?.destination ?? null);
  const [name, setName] = useState(initial?.name ?? "");
  const [nameTouched, setNameTouched] = useState(editing);
  const [start, setStart] = useState(initial?.start ?? "");
  const [end, setEnd] = useState(initial?.end ?? "");
  const [timezone, setTimezone] = useState(initial?.destination.timezone ?? "");
  const [localCurrency, setLocalCurrency] = useState(initial?.destination.localCurrency ?? "");
  const [homeCurrency, setHomeCurrency] = useState(initial?.homeCurrency ?? "ILS");
  const [shiftPlan, setShiftPlan] = useState(true);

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

  // What the new dates do to the day plan (edit only).
  const datesValid = !!start && !!end && end >= start;
  const shift = initial && start && start !== initial.start ? daysBetween(initial.start, start) : 0;
  const shifting = shift !== 0 && shiftPlan;
  const movedDays = planDays.map((d) => (shifting ? addDays(d, shift) : d));
  const early = datesValid ? movedDays.filter((d) => d < start).length : 0;
  const late = datesValid ? movedDays.filter((d) => d > end).length : 0;
  const datesChanged = !!initial && (start !== initial.start || end !== initial.end);

  return (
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
          <input id="start" name="start" type="date" required value={start}
            onChange={(e) => setStart(e.target.value)} className={field} />
        </div>
        <div className="flex flex-col gap-1.5">
          <label htmlFor="end" className="text-sm font-medium">חזרה</label>
          <input id="end" name="end" type="date" required value={end} min={start || undefined}
            onChange={(e) => setEnd(e.target.value)} className={field} />
        </div>
      </div>
      {datesChanged && planDays.length > 0 && datesValid && (
        <div className="flex flex-col gap-2 rounded-xl border border-line bg-ground p-3 text-sm">
          {shift !== 0 && (
            <label className="flex items-start gap-2">
              <input type="checkbox" name="shiftPlan" checked={shiftPlan}
                onChange={(e) => setShiftPlan(e.target.checked)} className="mt-1 size-4 accent-teal" />
              <span>
                להזיז את התוכנית יחד עם התאריכים
                <span className="block text-xs text-muted">
                  כל {planDays.length} הפריטים בלו״ז יזוזו {Math.abs(shift)} {Math.abs(shift) === 1 ? "יום" : "ימים"} {shift > 0 ? "קדימה" : "אחורה"}.
                </span>
              </span>
            </label>
          )}
          {early + late > 0 ? (
            <p className="text-xs text-[#8F3414]">
              {early > 0 && <>{early} {early === 1 ? "פריט נופל" : "פריטים נופלים"} לפני היציאה ויעברו לתחילת היום הראשון. </>}
              {late > 0 && <>{late} {late === 1 ? "פריט נופל" : "פריטים נופלים"} אחרי החזרה ויעברו לסוף היום האחרון.</>}
            </p>
          ) : (
            <p className="text-xs text-muted">כל הפריטים בלו״ז נשארים בתוך תאריכי הטיול.</p>
          )}
        </div>
      )}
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
                readOnly={homeCurrencyLocked} aria-describedby={homeCurrencyLocked ? "homeCurrencyNote" : undefined}
                value={homeCurrency} onChange={(e) => setHomeCurrency(e.target.value.toUpperCase())}
                className={`${field} h-10 text-left uppercase ${homeCurrencyLocked ? "bg-ground text-muted" : ""}`} />
            </div>
          </div>
          {homeCurrencyLocked && (
            <span id="homeCurrencyNote" className="text-xs text-muted">מטבע הבית נעול כי כבר יש הוצאות בטיול.</span>
          )}
          {!picked.localCurrency && (
            <span className="text-xs text-muted">לא זיהינו את המטבע המקומי. הקלידו קוד בן 3 אותיות (למשל USD).</span>
          )}
          {/^[A-Z]{3}$/.test(localCurrency) && !RATE_CURRENCIES.includes(localCurrency) && (
            <span className="text-xs text-muted">אין שערי המרה ל-{localCurrency}: הוצאות במטבע הזה לא יומרו למטבע הבית.</span>
          )}
        </fieldset>
      )}
      <div className="flex flex-col gap-1.5">
        <label htmlFor="partner" className="text-sm font-medium">
          {editing ? "להזמין עוד מישהו/י (מייל)" : "מייל של מי שמצטרף/ת"}
        </label>
        <input id="partner" name="partner" type="email" dir="ltr" className={`${field} text-left`} />
        <span className="text-xs text-muted">יצטרפו לטיול ברגע שייכנסו עם המייל הזה.</span>
      </div>
      {state.message && <p role="alert" className="text-sm text-[#8F3414]">{state.message}</p>}
      <button type="submit" disabled={pending || !picked} className="btn btn-primary h-12">
        {editing ? (pending ? "שומר…" : "שמירת השינויים") : (pending ? "יוצר…" : "יצירת הטיול")}
      </button>
    </form>
  );
}
