"use client";

import { useActionState, useEffect, useRef, useState, type ClipboardEvent, type KeyboardEvent } from "react";
import { DndContext, KeyboardSensor, PointerSensor, TouchSensor, closestCenter, useSensor, useSensors, type DragEndEvent } from "@dnd-kit/core";
import { SortableContext, arrayMove, rectSortingStrategy, sortableKeyboardCoordinates, useSortable } from "@dnd-kit/sortable";
import { CSS } from "@dnd-kit/utilities";
import { MAX_TRIP_STOPS, RATE_CURRENCIES, type TripStop } from "@trip/core";
import { findDestinations } from "@/app/[locale]/setup/actions";
import type { DestinationOption } from "@/lib/places/destinations";
import { MAX_PARTNERS, daysBetween, flagEmoji, isEmail, joinNames, type TripFormState } from "@/lib/trip-form";

const field = "h-12 rounded-xl border border-line bg-surface px-4";
/** A field that holds chips plus a bare input: the box shows the focus ring, not the input. */
const chipBox =
  "flex min-h-12 flex-wrap items-center gap-1.5 rounded-xl border border-line bg-surface px-2 py-[7px] transition-[border-color,box-shadow] focus-within:border-teal focus-within:shadow-[0_0_0_3px_rgb(10_163_154/0.2)]";
const chipInput = "h-8 min-w-20 flex-1 border-0 bg-transparent px-1 outline-none shadow-none!";

/** A stop on the form. Picked from search, it also carries what the trip settings start from. */
type Stop = TripStop & { timezone?: string; localCurrency?: string };

export type TripFormInitial = {
  name: string;
  start: string;
  end: string;
  stops: TripStop[];
  timezone: string;
  localCurrency: string;
  homeCurrency: string;
};

function addDays(iso: string, n: number): string {
  const d = new Date(`${iso}T00:00:00Z`);
  d.setUTCDate(d.getUTCDate() + n);
  return d.toISOString().slice(0, 10);
}

const sameStop = (a: { lat: number; lng: number }, b: { lat: number; lng: number }) => a.lat === b.lat && a.lng === b.lng;

/** "אנגליה, בריטניה" out of "לונדון, אנגליה, בריטניה". */
function region(o: DestinationOption): string {
  return o.label.startsWith(`${o.destination}, `) ? o.label.slice(o.destination.length + 2) : "";
}

function RemoveButton({ label, onClick, className = "" }: { label: string; onClick: () => void; className?: string }) {
  return (
    <button type="button" aria-label={label} onClick={onClick}
      className={`grid size-6 place-items-center rounded-full transition-colors hover:bg-black/5 ${className}`}>
      <svg viewBox="0 0 16 16" className="size-3" aria-hidden="true">
        <path d="M4 4l8 8M12 4l-8 8" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" />
      </svg>
    </button>
  );
}

const stopId = (s: { lat: number; lng: number }) => `${s.lat},${s.lng}`;

/** A city chip. Drag it to change the route's order (long-press on a phone). */
function StopChip({ stop, onRemove }: { stop: Stop; onRemove: () => void }) {
  const { attributes, listeners, setNodeRef, transform, transition, isDragging } = useSortable({ id: stopId(stop) });
  return (
    <span ref={setNodeRef} {...attributes} {...listeners}
      style={{ transform: CSS.Translate.toString(transform), transition }}
      className={`inline-flex h-8 touch-manipulation cursor-grab items-center gap-1.5 rounded-full bg-teal-tint ps-2.5 pe-1 text-sm font-medium text-teal-ink ${isDragging ? "z-10 shadow-float" : ""}`}>
      <span aria-hidden="true" className="text-base leading-none">{flagEmoji(stop.countryCode)}</span>
      {stop.destination}
      <RemoveButton label={`הסרת ${stop.destination}`} onClick={onRemove} />
    </span>
  );
}

/**
 * The trip's setup fields: destinations, name, dates, destination settings and companions' emails.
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
  const [stops, setStops] = useState<Stop[]>(initial?.stops ?? []);
  const [query, setQuery] = useState("");
  const [options, setOptions] = useState<DestinationOption[]>([]);
  const [active, setActive] = useState(0);
  const [searching, setSearching] = useState(false);
  const [name, setName] = useState(initial?.name ?? "");
  const [nameTouched, setNameTouched] = useState(editing);
  const [start, setStart] = useState(initial?.start ?? "");
  const [end, setEnd] = useState(initial?.end ?? "");
  const [timezone, setTimezone] = useState(initial?.timezone ?? "");
  const [localCurrency, setLocalCurrency] = useState(initial?.localCurrency ?? "");
  const [homeCurrency, setHomeCurrency] = useState(initial?.homeCurrency ?? "ILS");
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [shiftPlan, setShiftPlan] = useState(true);
  const [partners, setPartners] = useState<string[]>([]);
  const [draft, setDraft] = useState("");
  const destInput = useRef<HTMLInputElement>(null);
  const sensors = useSensors(
    useSensor(PointerSensor, { activationConstraint: { distance: 5 } }),
    useSensor(TouchSensor, { activationConstraint: { delay: 200, tolerance: 6 } }),
    useSensor(KeyboardSensor, { coordinateGetter: sortableKeyboardCoordinates }),
  );

  function onStopDragEnd({ active: a, over }: DragEndEvent) {
    if (!over || a.id === over.id) return;
    const from = stops.findIndex((s) => stopId(s) === a.id);
    const to = stops.findIndex((s) => stopId(s) === over.id);
    if (from >= 0 && to >= 0) changeStops(arrayMove(stops, from, to));
  }

  // Search as the user types, a moment after they stop.
  useEffect(() => {
    const q = query.trim();
    if (q.length < 2) return;
    let live = true;
    const id = setTimeout(async () => {
      setSearching(true);
      const found = await findDestinations(q).catch(() => []);
      if (live) {
        setOptions(found);
        setActive(0);
        setSearching(false);
      }
    }, 350);
    return () => {
      live = false;
      clearTimeout(id);
      setSearching(false);
    };
  }, [query]);

  /** Sets the route. A new first stop from search brings its timezone and currency along. */
  function changeStops(next: Stop[]) {
    const first = next[0];
    if (first && (!stops[0] || !sameStop(first, stops[0])) && first.timezone) {
      setTimezone(first.timezone);
      setLocalCurrency(first.localCurrency ?? "");
    }
    setStops(next);
    if (!nameTouched) setName(next.length ? `טיול ל${joinNames(next.map((s) => s.destination))}` : "");
  }

  const shown = options.filter((o) => !stops.some((s) => sameStop(s, o)));
  const full = stops.length >= MAX_TRIP_STOPS;

  function pick(o: DestinationOption) {
    if (!full) {
      changeStops([...stops, {
        destination: o.destination, countryCode: o.countryCode, lat: o.lat, lng: o.lng, bbox: o.bbox,
        timezone: o.timezone, localCurrency: o.localCurrency,
      }]);
    }
    setQuery("");
    setOptions([]);
    destInput.current?.focus();
  }

  function onDestKey(e: KeyboardEvent<HTMLInputElement>) {
    if (e.key === "ArrowDown" && shown.length) {
      e.preventDefault();
      setActive((a) => (a + 1) % shown.length);
    } else if (e.key === "ArrowUp" && shown.length) {
      e.preventDefault();
      setActive((a) => (a - 1 + shown.length) % shown.length);
    } else if (e.key === "Enter") {
      // Enter picks a city here; it never submits the form half-filled.
      e.preventDefault();
      if (shown[active]) pick(shown[active]);
    } else if (e.key === "Escape") {
      setOptions([]);
    } else if (e.key === "Backspace" && !query && stops.length) {
      changeStops(stops.slice(0, -1));
    }
  }

  /** Turns typed or pasted text into email chips. Separators: space, comma, semicolon, new line. */
  function addEmails(text: string) {
    const found = text.split(/[\s,;]+/).map((s) => s.trim().toLowerCase()).filter(Boolean);
    if (found.length) setPartners((p) => [...new Set([...p, ...found])].slice(0, MAX_PARTNERS));
    setDraft("");
  }

  function onMailKey(e: KeyboardEvent<HTMLInputElement>) {
    if ((e.key === "Enter" || e.key === "," || e.key === ";" || e.key === " ") && draft.trim()) {
      e.preventDefault();
      addEmails(draft);
    } else if (e.key === "Backspace" && !draft && partners.length) {
      setPartners((p) => p.slice(0, -1));
    }
  }

  function onMailPaste(e: ClipboardEvent<HTMLInputElement>) {
    const text = e.clipboardData.getData("text");
    if (/[\s,;]/.test(text.trim())) {
      e.preventDefault();
      addEmails(`${draft}${text}`);
    }
  }

  const stopsValue = JSON.stringify(stops.map(({ destination, countryCode, lat, lng, bbox }) => ({ destination, countryCode, lat, lng, bbox })));
  const badEmail = partners.find((p) => !isEmail(p));
  const showSettings = stops.length > 0 && (settingsOpen || !localCurrency || !timezone);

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
        <label htmlFor="destination" className="text-sm font-medium">{stops.length > 1 ? "יעדים" : "יעד"}</label>
        <div className={chipBox} onClick={() => destInput.current?.focus()}>
          <DndContext id="trip-stops" sensors={sensors} collisionDetection={closestCenter} onDragEnd={onStopDragEnd}>
            <SortableContext items={stops.map(stopId)} strategy={rectSortingStrategy}>
              {stops.map((s, i) => (
                <StopChip key={stopId(s)} stop={s} onRemove={() => changeStops(stops.filter((_, j) => j !== i))} />
              ))}
            </SortableContext>
          </DndContext>
          <input id="destination" ref={destInput} autoComplete="off" value={query} disabled={full}
            placeholder={stops.length ? (full ? "" : "עוד עיר…") : "עיר, למשל רומא"}
            role="combobox" aria-expanded={shown.length > 0} aria-controls="destination-options"
            aria-activedescendant={shown.length ? `destination-option-${active}` : undefined}
            onKeyDown={onDestKey}
            onBlur={() => setTimeout(() => setOptions([]), 150)}
            onChange={(e) => {
              setQuery(e.target.value);
              if (e.target.value.trim().length < 2) setOptions([]);
            }} className={chipInput} />
        </div>
        <input type="hidden" name="stops" value={stopsValue} />
        {searching && <span className="text-xs text-muted">מחפש…</span>}
        {shown.length > 0 && (
          <ul id="destination-options" role="listbox"
            className="absolute inset-x-0 top-full z-10 mt-1 overflow-hidden rounded-xl border border-line bg-surface p-1 shadow-float">
            {shown.map((o, i) => (
              <li key={`${o.lat},${o.lng}`} id={`destination-option-${i}`} role="option" aria-selected={i === active}>
                <button type="button" tabIndex={-1} onMouseDown={(e) => e.preventDefault()} onClick={() => pick(o)}
                  onMouseEnter={() => setActive(i)}
                  className={`flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-start transition-colors ${i === active ? "bg-teal-tint" : ""}`}>
                  <span aria-hidden="true" className="w-7 text-center text-2xl leading-none">{flagEmoji(o.countryCode)}</span>
                  <span className="flex flex-col">
                    <span className="font-medium">{o.destination}</span>
                    {region(o) && <span className="text-xs text-muted">{region(o)}</span>}
                  </span>
                </button>
              </li>
            ))}
          </ul>
        )}
        {stops.length > 1 && (
          <span className="text-xs text-muted">הסדר כאן הוא סדר המסלול: גוררים עיר כדי להזיז אותה. אזור הזמן והמטבע נקבעים לפי העיר הראשונה.</span>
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
      {stops.length > 0 && !showSettings && (
        <div className="flex items-center justify-between gap-3 rounded-xl border border-line bg-ground px-3.5 py-2.5">
          <span className="flex flex-col gap-0.5">
            <span className="text-sm font-medium">הגדרות היעד</span>
            <span dir="ltr" className="text-end text-xs text-muted">{timezone} · {localCurrency} · {homeCurrency}</span>
          </span>
          <button type="button" onClick={() => setSettingsOpen(true)}
            className="px-1 py-2 text-sm font-medium text-teal-ink hover:text-ink">שינוי</button>
        </div>
      )}
      {stops.length > 0 && (
        <fieldset hidden={!showSettings} className="flex flex-col gap-3 rounded-xl border border-line p-3">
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
          {!localCurrency && (
            <span className="text-xs text-muted">לא זיהינו את המטבע המקומי. הקלידו קוד בן 3 אותיות (למשל USD).</span>
          )}
          {/^[A-Z]{3}$/.test(localCurrency) && !RATE_CURRENCIES.includes(localCurrency) && (
            <span className="text-xs text-muted">אין שערי המרה ל-{localCurrency}: הוצאות במטבע הזה לא יומרו למטבע הבית.</span>
          )}
        </fieldset>
      )}
      <div className="flex flex-col gap-1.5">
        <label htmlFor="partner" className="text-sm font-medium">
          {editing ? "להזמין עוד אנשים (מייל)" : "מי מצטרפים (מייל)"}
        </label>
        <div dir="ltr" className={chipBox} onClick={(e) => (e.currentTarget.querySelector("input") as HTMLInputElement | null)?.focus()}>
          {partners.map((p) => (
            <span key={p}
              className={`inline-flex h-8 items-center gap-1 rounded-full ps-2.5 pe-1 text-sm ${isEmail(p) ? "bg-ground" : "border border-[#e3a58c] bg-[#fff1ec] text-[#8F3414]"}`}>
              {p}
              <RemoveButton label={`הסרת ${p}`} onClick={() => setPartners((all) => all.filter((x) => x !== p))}
                className={isEmail(p) ? "text-muted" : ""} />
              <input type="hidden" name="partner" value={p} />
            </span>
          ))}
          <input id="partner" type="text" inputMode="email" autoComplete="off" dir="ltr" value={draft}
            placeholder={partners.length ? "" : "name@example.com"}
            onChange={(e) => setDraft(e.target.value)} onKeyDown={onMailKey} onPaste={onMailPaste}
            onBlur={() => draft.trim() && addEmails(draft)} className={chipInput} />
          {draft.trim() && <input type="hidden" name="partner" value={draft.trim().toLowerCase()} />}
        </div>
        {badEmail && <span className="text-xs text-[#8F3414]">״{badEmail}״ לא נראה כמו מייל.</span>}
        <span className="text-xs text-muted">
          Enter, פסיק או רווח מוסיפים מייל. אפשר להדביק כמה בבת אחת. ההזמנה תחכה להם כשייכנסו עם המייל שלהם.
        </span>
      </div>
      {state.message && <p role="alert" className="text-sm text-[#8F3414]">{state.message}</p>}
      <button type="submit" disabled={pending || stops.length === 0 || !!badEmail} className="btn btn-primary h-12">
        {editing ? (pending ? "שומר…" : "שמירת השינויים") : (pending ? "יוצר…" : "יצירת הטיול")}
      </button>
    </form>
  );
}
