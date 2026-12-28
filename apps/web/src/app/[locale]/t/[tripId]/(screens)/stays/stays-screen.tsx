"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useMemo, useState } from "react";
import {
  addDays, nightCoverage, nightsBetween,
  type ItineraryItem, type NightCover, type Stay, type TripDocument,
} from "@trip/core";
import { TripSwitcher } from "@/components/trip-switcher";
import { useTripData } from "@/lib/trip-data";
import { useStays } from "@/lib/stays/store";
import { useExpenses } from "@/lib/expenses/store";
import { useDocuments } from "@/lib/documents/store";
import { cityColor, cityName, hhmm, mapsHref } from "@/lib/stays/look";
import { UploadDialog, type UploadPreset } from "../documents/upload-dialog";
import { StayForm, type StayDraft } from "./stay-form";

export function StaysScreen() {
  const t = useTranslations("stays");
  const f = useFormat();
  const { tripName, days, destination, items, deleteItem } = useTripData();
  const { stays, add, remove } = useStays();
  const [draft, setDraft] = useState<StayDraft | null>(null);
  const [replacing, setReplacing] = useState<ItineraryItem | null>(null);
  const [upload, setUpload] = useState<UploadPreset | null>(null);
  const syncExpense = useExpenseSync();

  const hotels = stays.filter((s) => s.kind === "hotel");
  const transit = stays.filter((s) => s.kind === "transit");
  const cover = useMemo(() => nightCoverage(days, stays), [days, stays]);
  const covered = cover.filter((c) => c.stays.length > 0).length;
  const legacy = items.filter((i) => i.kind === "lodging").sort((a, b) => a.day.localeCompare(b.day));

  // Group by city in route order; hotels with no city last.
  const stops = destination.stops;
  const groups = useMemo(() => {
    const keys = [...stops.map((_, i) => i as number | null), null];
    return keys
      .map((k) => ({ stopIndex: k, list: hotels.filter((h) => (k === null ? h.stop_index == null || !stops[h.stop_index] : h.stop_index === k)) }))
      .filter((g) => g.list.length > 0);
  }, [hotels, stops]);

  /** A guess at the city of a night with no bed: the city of the hotel the night before. */
  const cityBefore = (night: string) => {
    const prev = hotels.filter((h) => h.check_in < night).at(-1);
    return prev?.stop_index ?? (stops.length === 1 ? 0 : null);
  };

  return (
    <div className="flex flex-col">
      <header className="flex flex-wrap items-center gap-3 border-b border-line bg-surface px-4 py-3 md:border-0 md:bg-transparent md:p-0">
        <div className="flex flex-1 flex-col">
          <h1 className="font-display text-xl font-bold md:text-2xl">{t("title")}</h1>
          <span className="text-xs text-muted md:hidden"><TripSwitcher name={tripName} variant="title" /></span>
        </div>
        <button type="button" onClick={() => setDraft({})} className="btn btn-dark h-11 px-4">{t("addHotel")}</button>
      </header>

      <div className="flex flex-col gap-5 p-4 md:px-0 md:pb-0">
        <NightsBar cover={cover} covered={covered}
          onAddHotel={(night) => setDraft({ checkIn: night, checkOut: addDays(night, 1), stopIndex: cityBefore(night) })}
          onTransit={(night) => add({ kind: "transit", name: t("transitName"), stopIndex: null, checkIn: night, checkOut: addDays(night, 1) })} />

        {legacy.length > 0 && (
          <section aria-label={t("fromScheduleLabel")} className="flex flex-col gap-2 rounded-2xl border border-sun bg-sun-tint p-4">
            <h2 className="font-bold text-sun-ink">{t("fromSchedule")}</h2>
            <p className="text-sm text-sun-ink">{t("fromScheduleHint")}</p>
            <ul className="flex flex-col gap-2">
              {legacy.map((i) => (
                <li key={i.id} className="flex flex-wrap items-center gap-3 rounded-xl bg-surface p-3">
                  <span className="text-sm text-muted">{f.shortDay(i.day)}</span>
                  <span className="flex-1 font-medium" dir="auto">{i.title}</span>
                  <button type="button" className="btn btn-soft h-9 px-3 text-sm"
                    onClick={() => { setReplacing(i); setDraft({ name: i.title ?? "", checkIn: i.day, checkOut: addDays(i.day, 1), notes: i.notes ?? undefined }); }}>
                    {t("move")}
                  </button>
                </li>
              ))}
            </ul>
          </section>
        )}

        {hotels.length === 0 && (
          <div className="flex flex-col items-center gap-3 rounded-2xl border border-dashed border-line bg-surface p-10 text-center">
            <p className="font-display text-lg font-bold">{t("empty")}</p>
            <p className="max-w-md text-sm text-muted">{t("emptyHint")}</p>
            <button type="button" onClick={() => setDraft({})} className="btn btn-primary h-11 px-5">{t("addFirst")}</button>
          </div>
        )}

        {groups.map((g) => (
          <section key={g.stopIndex ?? "none"} aria-label={cityName(stops, g.stopIndex) ?? t("noCity")} className="flex flex-col gap-3">
            {(stops.length > 1 || g.stopIndex === null) && (
              <h2 className="flex items-center gap-2 font-display text-lg font-bold">
                <span aria-hidden="true" className="size-3 rounded-full" style={{ background: cityColor(g.stopIndex) }} />
                {cityName(stops, g.stopIndex) ?? t("noCity")}
              </h2>
            )}
            <div className="grid gap-4 md:grid-cols-[repeat(auto-fill,minmax(280px,1fr))]">
              {g.list.map((s) => (
                <StayCard key={s.id} stay={s} onEdit={() => setDraft({ stay: s })} onPaid={syncExpense}
                  onUpload={() => setUpload({ stayId: s.id, title: t("docTitle", { name: s.name }).slice(0, 200), day: s.check_in })}
                  onDelete={() => { if (window.confirm(t("confirmDelete", { name: s.name }))) remove(s.id); }} />
              ))}
            </div>
          </section>
        ))}

        {transit.length > 0 && (
          <section aria-label={t("transitNights")} className="flex flex-col gap-2">
            <h2 className="font-display text-lg font-bold">{t("transitNights")}</h2>
            <ul className="flex flex-wrap gap-2">
              {transit.map((night) => (
                <li key={night.id} className="flex items-center gap-2 rounded-full border border-line bg-surface ps-3 text-sm">
                  {night.name} · {f.shortDay(night.check_in)}
                  <button type="button" onClick={() => remove(night.id)} aria-label={t("removeTransit", { name: night.name, date: f.shortDay(night.check_in) })}
                    className="btn btn-ghost size-9 rounded-full text-lg">×</button>
                </li>
              ))}
            </ul>
          </section>
        )}
      </div>

      <StayForm draft={draft} onClose={() => { setDraft(null); setReplacing(null); }}
        onSaved={(saved) => { syncExpense(saved); if (replacing) deleteItem(replacing.id); }} />
      <UploadDialog open={upload !== null} preset={upload} onClose={() => setUpload(null)} />
    </div>
  );
}

function NightsBar({ cover, covered, onAddHotel, onTransit }: {
  cover: NightCover[]; covered: number; onAddHotel: (night: string) => void; onTransit: (night: string) => void;
}) {
  const t = useTranslations("stays");
  const f = useFormat();
  const gaps = cover.filter((c) => c.stays.length === 0).map((c) => c.night);
  const doubles = cover.filter((c) => c.stays.filter((s) => s.kind === "hotel").length > 1).map((c) => c.night);
  const [picked, setPicked] = useState<string | null>(null);
  const gap = picked && gaps.includes(picked) ? picked : gaps[0] ?? null;
  if (cover.length === 0) return null;
  return (
    <section aria-label={t("nights")} className="flex flex-col gap-3 rounded-2xl border border-line bg-surface p-4 shadow-card">
      <div className="flex items-center justify-between text-sm">
        <h2 className="font-bold">{t("nights")}</h2>
        <span className="text-muted">{t("covered", { covered, total: cover.length })}</span>
      </div>
      <ol className="flex gap-1 overflow-x-auto pb-1">
        {cover.map((c) => {
          const hotel = c.stays.find((s) => s.kind === "hotel");
          const label = f.shortDay(c.night);
          if (!c.stays.length) {
            return (
              <li key={c.night} className="min-w-16 flex-1">
                <button type="button" onClick={() => setPicked(c.night)} aria-pressed={gap === c.night}
                  className={`flex h-16 w-full flex-col items-center justify-center rounded-lg border-2 border-dashed text-xs text-[#8F3414] ${
                    gap === c.night ? "border-[#D0532A] bg-[#FDEDE7]" : "border-[#E9A58C] bg-surface"}`}>
                  <b className="tabular-nums">{label}</b>{t("noBed")}
                </button>
              </li>
            );
          }
          const bg = hotel ? cityColor(hotel.stop_index) : "#1D2753";
          return (
            <li key={c.night} title={c.stays.map((s) => s.name).join(" + ")}
              className="flex h-16 min-w-16 flex-1 flex-col items-center justify-center gap-0.5 rounded-lg px-1 text-xs text-white"
              style={{ background: bg, backgroundImage: hotel ? undefined : "repeating-linear-gradient(135deg, transparent 0 6px, rgb(255 255 255 / .12) 6px 12px)" }}>
              <b className="tabular-nums">{label}</b>
              <span className="w-full truncate text-center opacity-90">{hotel ? hotel.name : t("onTheWay")}</span>
            </li>
          );
        })}
      </ol>
      {gap && (
        <div className="flex flex-wrap items-center gap-2 text-sm">
          <span className="font-medium text-[#8F3414]">{t("missing", { date: f.shortDay(gap) })}</span>
          <button type="button" onClick={() => onAddHotel(gap)} className="btn btn-soft h-9 px-3 text-sm">{t("addForNight")}</button>
          <button type="button" onClick={() => onTransit(gap)} className="btn btn-outline h-9 px-3 text-sm">{t("markTransit")}</button>
        </div>
      )}
      {doubles.length > 0 && (
        <p className="text-sm font-medium text-sun-ink">{t("double", { dates: doubles.map(f.shortDay).join(", ") })}</p>
      )}
    </section>
  );
}

function StayCard({ stay: s, onEdit, onPaid, onUpload, onDelete }: {
  stay: Stay; onEdit: () => void; onPaid: (s: Stay) => void; onUpload: () => void; onDelete: () => void;
}) {
  const t = useTranslations("stays");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const f = useFormat();
  const { destination } = useTripData();
  const { update } = useStays();
  const { expenses } = useExpenses();
  const { docs, hrefOf } = useDocuments();
  const [copied, setCopied] = useState(false);
  const nights = nightsBetween(s.check_in, s.check_out);
  const color = cityColor(s.stop_index);
  const city = cityName(destination.stops, s.stop_index);
  const linkedDocs = docs.filter((d) => d.stay_id === s.id);
  const expense = expenses.find((e) => e.stay_id === s.id);

  async function copy() {
    if (!s.confirmation) return;
    await navigator.clipboard?.writeText(s.confirmation).catch(() => {});
    setCopied(true);
    setTimeout(() => setCopied(false), 1500);
  }

  async function markPaid() {
    if (s.price == null || !s.currency) return;
    if (await update(s.id, toInput(s, { payment: "paid" }))) onPaid({ ...s, payment: "paid" });
  }

  return (
    <article className="flex flex-col gap-3 rounded-2xl border border-line bg-surface p-4 shadow-card">
      <div className="flex items-center justify-between gap-2">
        {city ? (
          <span className="rounded-full px-2.5 py-0.5 text-xs font-bold" style={{ color, background: `${color}1A` }}>{city}</span>
        ) : <span />}
        {s.provider && <span className="text-xs text-muted">{s.provider}</span>}
      </div>
      <h3 className="font-display text-lg font-bold leading-tight" dir="auto">{s.name}</h3>

      <dl className="flex flex-wrap gap-x-5 gap-y-2 text-sm">
        <Field label={tc("checkIn")} value={`${f.shortDay(s.check_in)}${s.check_in_time ? ` · ${hhmm(s.check_in_time)}` : ""}`} />
        <Field label={tc("checkOut")} value={`${f.shortDay(s.check_out)}${s.check_out_time ? ` · ${hhmm(s.check_out_time)}` : ""}`} />
        <Field label={t("nights")} value={String(nights)} />
      </dl>

      {(s.address || s.lat != null) && (
        <a href={mapsHref(s)} target="_blank" rel="noreferrer" className="text-sm underline-offset-2 hover:underline" dir="auto">
          {s.address ?? t("openInMaps")}
        </a>
      )}

      <dl className="flex flex-wrap gap-x-5 gap-y-2 text-sm">
        {s.confirmation && (
          <div className="flex flex-col">
            <dt className="text-xs text-muted">{t("confirmation")}</dt>
            <dd>
              <button type="button" onClick={copy} className="font-medium tabular-nums" dir="ltr" title={t("copy")}>
                {s.confirmation}{copied ? " ✓" : ""}
              </button>
            </dd>
          </div>
        )}
        {s.price != null && s.currency && (
          <Field label={t("price")} value={`${f.money(s.price, s.currency)} · ${s.payment ? tl(`payment.${s.payment}`) : ""}`}
            tone={s.payment === "at_property" ? "warn" : undefined} />
        )}
        {s.phone && (
          <div className="flex flex-col">
            <dt className="text-xs text-muted">{t("phone")}</dt>
            <dd><a href={`tel:${s.phone}`} dir="ltr" className="font-medium">{s.phone}</a></dd>
          </div>
        )}
      </dl>

      {s.free_cancel_until && (
        <p className="rounded-lg bg-accent-tint px-3 py-1.5 text-xs text-accent-ink">{t("freeCancel", { date: f.shortDay(s.free_cancel_until) })}</p>
      )}
      {s.payment === "at_property" && (
        <div className="flex items-center justify-between gap-2 rounded-lg bg-sun-tint px-3 py-1.5 text-xs text-sun-ink">
          <span>{t("payThere")}</span>
          <button type="button" onClick={markPaid} className="btn btn-dark h-8 shrink-0 px-2.5 text-xs">{t("markPaid")}</button>
        </div>
      )}
      {s.notes && <p className="whitespace-pre-line text-sm text-muted" dir="auto">{s.notes}</p>}

      {linkedDocs.length > 0 && (
        <ul className="flex flex-col gap-1">
          {linkedDocs.map((d) => <DocLink key={d.id} doc={d} href={hrefOf(d)} />)}
        </ul>
      )}

      <div className="mt-auto flex flex-wrap gap-1.5 border-t border-line pt-3">
        <button type="button" onClick={onEdit} className="chip h-9 px-3 text-sm">{t("edit")}</button>
        <button type="button" onClick={onUpload} className="chip h-9 px-3 text-sm">{t("uploadConfirmation")}</button>
        {s.url && <a href={s.url} target="_blank" rel="noreferrer" className="chip h-9 px-3 text-sm">{t("booking")}</a>}
        {expense && <span className="chip h-9 px-3 text-sm" title={t("inExpensesHint")}>{t("inExpenses")}</span>}
        <button type="button" onClick={onDelete} className="chip ms-auto h-9 px-3 text-sm text-[#8F3414]">{t("delete")}</button>
      </div>
    </article>
  );
}

function Field({ label, value, tone }: { label: string; value: string; tone?: "warn" }) {
  return (
    <div className="flex flex-col">
      <dt className="text-xs text-muted">{label}</dt>
      <dd className={`font-medium tabular-nums ${tone === "warn" ? "text-sun-ink" : ""}`}>{value}</dd>
    </div>
  );
}

function DocLink({ doc, href }: { doc: TripDocument; href: string | null }) {
  const cls = "flex items-center gap-2 rounded-lg bg-ground px-3 py-2 text-sm";
  const icon = (
    <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" className="text-accent-ink">
      <path d="M7 3h7l5 5v13H7zM14 3v5h5" />
    </svg>
  );
  return (
    <li>
      {href ? (
        <a href={href} target="_blank" rel="noreferrer" className={`${cls} hover:bg-accent-tint`}>{icon}<span className="truncate">{doc.title}</span></a>
      ) : (
        <span className={`${cls} text-muted`}>{icon}<span className="truncate">{doc.title}</span></span>
      )}
    </li>
  );
}

/** A hotel row back in the form's shape, with some fields changed. */
function toInput(s: Stay, patch: { payment?: "paid" | "at_property" }) {
  return {
    kind: s.kind, name: s.name, stopIndex: s.stop_index, address: s.address ?? undefined,
    lat: s.lat ?? undefined, lng: s.lng ?? undefined, checkIn: s.check_in, checkOut: s.check_out,
    checkInTime: s.check_in_time ?? undefined, checkOutTime: s.check_out_time ?? undefined,
    confirmation: s.confirmation ?? undefined, provider: s.provider ?? undefined, url: s.url ?? undefined,
    phone: s.phone ?? undefined, price: s.price ?? undefined, currency: s.currency ?? undefined,
    payment: patch.payment ?? s.payment ?? undefined, freeCancelUntil: s.free_cancel_until ?? undefined,
    notes: s.notes ?? undefined,
  };
}

/**
 * Keeps one lodging expense per paid hotel: created when a hotel with a price is saved as paid, and
 * its amount kept in step when the price changes. Never deletes an expense: people may have edited it.
 * Runs only after a save on this device, so two phones never both create it.
 */
function useExpenseSync() {
  const t = useTranslations("stays");
  const { expenses, add, update, me } = useExpenses();
  return (s: Stay) => {
    if (!me || s.kind !== "hotel" || s.payment !== "paid" || s.price == null || !s.currency) return;
    const e = expenses.find((x) => x.stay_id === s.id);
    const description = t("expenseText", { name: s.name, count: nightsBetween(s.check_in, s.check_out) }).slice(0, 300);
    if (!e) {
      void add({
        amount: s.price, currency: s.currency, category: "lodging", paidBy: me, spentOn: s.check_in,
        description, isShared: true, placeId: null, itineraryItemId: null, stayId: s.id,
      });
    } else if (Number(e.amount) !== s.price || e.currency !== s.currency) {
      void update(e, {
        amount: s.price, currency: s.currency, category: e.category, paidBy: e.paid_by, spentOn: e.spent_on,
        description: e.description ?? description, isShared: e.is_shared, placeId: e.place_id,
        itineraryItemId: e.itinerary_item_id,
      });
    }
  };
}
