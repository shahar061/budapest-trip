"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useMemo, useState } from "react";
import {
  addDays, dayColor, nightCoverage, nightsBetween,
  type ItineraryItem, type NightCover, type Stay, type TripDocument,
} from "@trip/core";
import { NightPill } from "@/components/night-pill";
import { TripSwitcher } from "@/components/trip-switcher";
import { useTripData } from "@/lib/trip-data";
import { nightRuns, type NightRun } from "@/lib/stays/nights";
import { useStays } from "@/lib/stays/store";
import { useExpenses } from "@/lib/expenses/store";
import { useDocuments } from "@/lib/documents/store";
import { cityColor, cityName, hhmm, mapsHref } from "@/lib/stays/look";
import { useIsDesktop } from "@/lib/use-is-desktop";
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
  const desktop = useIsDesktop();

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
      <header className="flex flex-wrap items-center gap-3 border-b border-line bg-surface px-4 py-3 md:border-0 md:bg-transparent md:px-0 md:pt-6 md:pb-4">
        <div className="flex flex-1 flex-col">
          <h1 className="font-display text-xl font-bold md:hidden">{t("title")}</h1>
          <h2 className="hidden font-title text-[32px] leading-tight font-bold md:block">{t("whereYouSleep")}</h2>
          <span className="text-xs text-muted md:hidden"><TripSwitcher name={tripName} variant="title" /></span>
        </div>
        <button type="button" onClick={() => setDraft({})} className={`btn h-11 px-4 md:rounded-full md:px-5 ${desktop ? "btn-primary" : "btn-dark"}`}>{t("addHotel")}</button>
      </header>

      <div className="flex flex-col gap-5 p-4 md:gap-7 md:p-0">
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
          <section key={g.stopIndex ?? "none"} aria-label={cityName(stops, g.stopIndex) ?? t("noCity")} className="flex flex-col gap-3 md:gap-1">
            {(stops.length > 1 || g.stopIndex === null) && (
              <h2 className="flex items-center gap-2 font-display text-lg font-bold">
                <span aria-hidden="true" className="size-3 rounded-full" style={{ background: cityColor(g.stopIndex) }} />
                {cityName(stops, g.stopIndex) ?? t("noCity")}
              </h2>
            )}
            <div className="grid gap-4 md:gap-0">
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
  const { days } = useTripData();
  const [picked, setPicked] = useState<string | null>(null);
  const gap = picked && gaps.includes(picked) ? picked : gaps[0] ?? null;
  if (cover.length === 0) return null;
  return (
    <section aria-label={t("nights")} className="flex flex-col gap-3 rounded-2xl border border-line bg-surface p-4 shadow-card md:rounded-none md:border-0 md:p-0 md:shadow-none">
      <div className="flex items-center justify-between text-sm md:hidden">
        <h2 className="font-bold">{t("nights")}</h2>
        <span className="text-muted">{t("covered", { covered, total: cover.length })}</span>
      </div>
      <NightsRibbon runs={nightRuns(cover)} days={days} picked={gap} onPick={setPicked} />
      <ol className="flex gap-1 overflow-x-auto pb-1 md:hidden">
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

/** Computers: the days across the top, and each hotel from the middle of its first day to the middle of its last. */
function NightsRibbon({ runs, days, picked, onPick }: { runs: NightRun[]; days: string[]; picked: string | null; onPick: (night: string) => void }) {
  const f = useFormat();
  return (
    <div className="hidden overflow-x-auto pb-1 md:block">
      <div className="grid gap-y-2.5" style={{ gridTemplateColumns: `repeat(${days.length * 2}, minmax(38px, 1fr))` }}>
        {days.map((d, i) => (
          <span key={d} className="truncate text-[15px] font-bold" style={{ gridRow: 1, gridColumn: `${i * 2 + 1} / span 2`, color: dayColor(i) }}>{f.shortDay(d)}</span>
        ))}
        {runs.map((run) => {
          const at = { gridRow: 2, gridColumn: `${run.start * 2 + 2} / span ${run.length * 2}` };
          return run.stays.length ? <div key={run.night} className="min-w-0 pe-1.5" style={at}><NightPill run={run} /></div> : (
            <button key={run.night} type="button" onClick={() => onPick(run.night)} aria-pressed={picked === run.night} style={at}
              className="me-1.5 min-w-0 rounded-full transition-colors hover:bg-coral-tint aria-pressed:bg-coral-tint"><NightPill run={run} /></button>
          );
        })}
      </div>
    </div>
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
  const desktop = useIsDesktop();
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

  if (desktop) {
    const when = (day: string, time: string | null) => [f.shortDay(day), hhmm(time)].filter(Boolean).join(", ");
    return (
      <article className="flex flex-wrap items-start gap-x-8 gap-y-3 border-t border-ink/10 py-5">
        <div className="flex min-w-64 flex-1 flex-col gap-2">
          <div>
            <h3 className="font-title text-[26px] leading-tight font-bold break-words"><bdi>{s.name}</bdi></h3>
            {(s.address || s.lat != null) && (
              <a href={mapsHref(s)} target="_blank" rel="noreferrer" className="text-[15px] text-muted underline-offset-2 hover:underline" dir="auto">
                {s.address ?? t("openInMaps")}
              </a>
            )}
          </div>
          {s.notes && <p className="text-[15px] whitespace-pre-line"><bdi>{s.notes}</bdi></p>}
          <div className="flex flex-wrap items-center gap-1.5 pt-1">
            {linkedDocs.map((d) => {
              const href = hrefOf(d);
              const cls = "flex h-11 max-w-72 items-center rounded-full bg-lavender px-4 text-[15px] font-medium";
              return href
                ? <a key={d.id} href={href} target="_blank" rel="noreferrer" className={`${cls} hover:bg-accent-tint`}><span className="truncate" dir="auto">{d.title}</span></a>
                : <span key={d.id} className={`${cls} text-muted`}><span className="truncate" dir="auto">{d.title}</span></span>;
            })}
            {s.url && <a href={s.url} target="_blank" rel="noreferrer" className={QUIET}>{t("booking")}</a>}
            <button type="button" onClick={onEdit} className={QUIET}>{t("edit")}</button>
            <button type="button" onClick={onUpload} className={QUIET}>{t("uploadConfirmation")}</button>
            <button type="button" onClick={onDelete} className={`${QUIET} hover:text-[#C2183E]`}>{t("delete")}</button>
          </div>
        </div>
        <dl className="grid w-72 grid-cols-[auto_1fr] gap-x-4 gap-y-1.5 text-[15px]">
          <Fact label={tc("checkIn")}>{when(s.check_in, s.check_in_time)}</Fact>
          <Fact label={tc("checkOut")}>{when(s.check_out, s.check_out_time)}</Fact>
          {s.price != null && s.currency && (
            <Fact label={t("price")}>{[f.money(s.price, s.currency), s.payment && tl(`payment.${s.payment}`)].filter(Boolean).join(", ")}</Fact>
          )}
          {s.provider && <Fact label={t("bookedVia")}><span dir="auto">{s.provider}</span></Fact>}
          {s.confirmation && (
            <Fact label={t("confirmation")}>
              <button type="button" onClick={copy} className="font-bold underline-offset-2 hover:underline" dir="ltr" title={t("copy")}>{s.confirmation}{copied ? " ✓" : ""}</button>
            </Fact>
          )}
          {s.phone && <Fact label={t("phone")}><a href={`tel:${s.phone}`} dir="ltr">{s.phone}</a></Fact>}
          {s.free_cancel_until && <dd className="col-span-2 text-accent-ink">{t("freeCancel", { date: f.shortDay(s.free_cancel_until) })}</dd>}
          {s.payment === "at_property" && (
            <dd className="col-span-2 flex items-center justify-between gap-3 rounded-2xl bg-sun-tint py-1.5 ps-3.5 pe-1.5 text-sm text-sun-ink">
              {t("payThere")}
              <button type="button" onClick={markPaid} className="btn h-9 shrink-0 rounded-full bg-ink px-3.5 text-sm text-white">{t("markPaid")}</button>
            </dd>
          )}
        </dl>
      </article>
    );
  }

  return (
    <article className="flex flex-col gap-3 rounded-2xl border border-line bg-surface p-4 shadow-card md:hidden">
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

const QUIET = "flex h-11 items-center rounded-full px-3 text-[15px] font-medium text-muted transition-colors hover:bg-lavender hover:text-ink";

function Fact({ label, children }: { label: string; children: React.ReactNode }) {
  return <><dt className="text-muted">{label}</dt><dd className="min-w-0 font-bold break-words tabular-nums">{children}</dd></>;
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
