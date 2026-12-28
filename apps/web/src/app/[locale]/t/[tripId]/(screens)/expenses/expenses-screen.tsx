"use client";

import { useLocale, useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useEffect, useMemo, useRef, useState } from "react";
import { dayColor, settle, toHome } from "@trip/core";
import { useExpenses, type LedgerExpense } from "@/lib/expenses/store";
import { useTripData } from "@/lib/trip-data";
import { tripToday } from "@/lib/days";
import { useOnline } from "@/lib/offline/use-online";
import { ExpenseForm } from "./expense-form";
import { CATEGORY_ORDER, EXPENSE_COLOR, ExpenseBadge, PAYER_TINT } from "./look";

const home = (e: LedgerExpense) => toHome(e.amount, e.rate_to_home);
/** Formats an amount in the trip's home currency, rounded to whole units. */
function useHomeMoney(): { homeCurrency: string; homeMoney: (n: number) => string } {
  const f = useFormat();
  const { homeCurrency } = useTripData().destination;
  return { homeCurrency, homeMoney: (n: number) => f.money(Math.round(n), homeCurrency) };
}
const sumHome = (list: LedgerExpense[]) => list.reduce((s, e) => s + home(e), 0);

/** "Today · Sun 27.12" for today and yesterday, else just the date. */
function useDayTitle(today: string): (iso: string) => string {
  const t = useTranslations("expenses");
  const f = useFormat();
  const y = new Date(`${today}T00:00:00Z`);
  y.setUTCDate(y.getUTCDate() - 1);
  const yesterday = y.toISOString().slice(0, 10);
  return (iso) => {
    const date = f.shortDay(iso);
    return iso === today ? t("todayDate", { date }) : iso === yesterday ? t("yesterdayDate", { date }) : date;
  };
}

/** The expenses tab: running total, quick add, and a ledger grouped by day (newest first). */
export function ExpensesScreen() {
  const t = useTranslations("expenses");
  const { expenses } = useExpenses();
  const { days, destination } = useTripData();
  const { homeMoney } = useHomeMoney();
  const [summaryOpen, setSummaryOpen] = useState(false);
  const [editId, setEditId] = useState<string | null>(null);
  const editing = expenses.find((e) => e.id === editId) ?? null;
  const today = tripToday(destination.timezone);
  const dayTitle = useDayTitle(today);

  const groups = useMemo(() => {
    const byDay = new Map<string, LedgerExpense[]>();
    for (const e of expenses) byDay.set(e.spent_on, [...(byDay.get(e.spent_on) ?? []), e]);
    return [...byDay.entries()]
      .sort(([a], [b]) => b.localeCompare(a))
      .map(([day, list]) => ({ day, list: list.sort((a, b) => b.created_at.localeCompare(a.created_at)) }));
  }, [expenses]);

  const total = sumHome(expenses);
  const dayIndex = days.indexOf(today);

  return (
    <>
      <header className="flex h-14 flex-none items-center justify-between border-b border-line bg-surface px-4 md:hidden">
        <h1 className="font-display text-lg font-bold">{t("title")}</h1>
        <button type="button" onClick={() => setSummaryOpen(true)}
          className="btn btn-soft h-11 px-3 text-[13px]">{t("summaryButton")}</button>
      </header>

      <main className="mx-auto flex w-full max-w-2xl flex-col gap-3 px-4 py-3 md:grid md:max-w-none md:grid-cols-[minmax(0,1fr)_260px] md:grid-rows-[auto_1fr] md:items-start md:gap-x-5 md:gap-y-2 md:px-5 md:pt-6 md:pb-8 lg:grid-cols-[minmax(0,1fr)_384px] lg:gap-x-8 lg:px-7">
        <section aria-label={t("totalLabel")} className="flex items-end justify-between rounded-xl border border-line bg-surface px-3.5 py-3 shadow-card md:gap-5 md:border-0 md:p-0 md:shadow-none">
          <div>
            <div className="text-[13px] text-muted">{t("soFar")}</div>
            <div className="font-display text-[28px] font-bold leading-tight tabular-nums md:font-title md:text-[52px] md:leading-none md:font-extrabold">{homeMoney(total)}</div>
          </div>
          <div className="text-end text-xs text-muted md:ms-auto md:text-[15px]">
            <div className="tabular-nums">{t("count", { count: expenses.length })}</div>
            {dayIndex >= 0 && <div>{t("dayOf", { day: dayIndex + 1, total: days.length })}</div>}
          </div>
          <button type="button" onClick={() => setSummaryOpen(true)} className="btn hidden h-11 rounded-full bg-lavender px-5 text-[15px] md:flex">{t("summaryButton")}</button>
        </section>

        <section aria-label={t("quickAdd")} className="rounded-xl border border-line bg-surface p-3.5 shadow-card md:sticky md:top-4 md:z-10 md:col-start-2 md:row-span-2 md:row-start-1 md:-mt-[84px] md:rounded-[20px] md:border-0 md:p-5 md:shadow-float lg:p-6">
          <h2 className="hidden pb-3 font-title text-[26px] leading-tight font-bold md:block">{t("quickAdd")}</h2>
          <ExpenseForm expense={null} compact />
        </section>

        <div className="flex flex-col gap-3 md:gap-7 md:pt-5">
          {groups.length === 0 && <p className="py-8 text-center text-muted">{t("empty")}</p>}
          {groups.map((g) => (
            <section key={g.day} aria-label={dayTitle(g.day)} className="flex flex-col gap-1.5 md:gap-0">
              <h2 style={{ "--day": days.includes(g.day) ? dayColor(days.indexOf(g.day)) : "var(--color-ink)" } as React.CSSProperties}
                className="flex justify-between text-xs font-bold text-muted md:border-b-[3px] md:border-(--day) md:pb-2 md:font-title md:text-[26px] md:leading-tight md:text-(--day)">
                <span>{dayTitle(g.day)}</span>
                <span className="tabular-nums">{homeMoney(sumHome(g.list))}</span>
              </h2>
              <ul className="overflow-hidden rounded-xl border border-line bg-surface shadow-card md:rounded-none md:border-0 md:shadow-none">
                {g.list.map((e) => (
                  <li key={e.id} className="border-line not-last:border-b md:border-b md:border-ink/10">
                    <ExpenseRow expense={e} onOpen={() => setEditId(e.id)} />
                  </li>
                ))}
              </ul>
            </section>
          ))}
        </div>
      </main>

      <SummarySheet open={summaryOpen} onClose={() => setSummaryOpen(false)} />
      <EditSheet expense={editing} onClose={() => setEditId(null)} />
    </>
  );
}

function ExpenseRow({ expense: e, onOpen }: { expense: LedgerExpense; onOpen: () => void }) {
  const t = useTranslations("expenses");
  const tl = useTranslations("labels");
  const f = useFormat();
  const { members, nameOf } = useExpenses();
  const { items, placeById } = useTripData();
  const { homeCurrency, homeMoney } = useHomeMoney();
  const linked = e.itinerary_item_id
    ? (() => {
        const it = items.find((i) => i.id === e.itinerary_item_id);
        return it?.title ?? (it?.place_id ? placeById.get(it.place_id)?.name : null);
      })()
    : e.place_id ? placeById.get(e.place_id)?.name : null;
  const sub = [tl(`expense.${e.category}`), linked, !e.is_shared && t("personal"), e.pending && t("pending")]
    .filter(Boolean).join(" · ");
  const payerIdx = Math.max(0, members.findIndex((m) => m.user_id === e.paid_by));
  const payer = nameOf(e.paid_by);

  return (
    <button type="button" onClick={onOpen} className="flex min-h-[54px] w-full items-center gap-2.5 px-3 py-2 text-start md:px-0 md:py-2.5 md:hover:bg-lavender">
      <ExpenseBadge category={e.category} size={28} />
      <span className="min-w-0 flex-1">
        <span className="block truncate font-medium">{e.description || tl(`expense.${e.category}`)}</span>
        <span className={`block truncate text-xs ${e.pending ? "text-sun-ink" : "text-muted"}`}>{sub}</span>
      </span>
      <span title={t("paidByName", { name: payer })} aria-label={t("paidByName", { name: payer })}
        className={`flex size-7 flex-none items-center justify-center rounded-full text-xs font-bold ${PAYER_TINT[payerIdx % 2]}`}>
        {payer.slice(0, 1)}
      </span>
      <span className="flex-none text-end tabular-nums">
        <span className="block font-bold">{f.money(e.amount, e.currency)}</span>
        {e.currency !== homeCurrency && <span className="block text-xs text-muted">≈ {homeMoney(home(e))}</span>}
      </span>
    </button>
  );
}

function useDialog(open: boolean) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (open && !d.open) d.showModal();
    if (!open && d.open) d.close();
  }, [open]);
  return ref;
}

const sheet =
  "m-0 mt-auto max-h-[90dvh] w-full max-w-none overflow-y-auto rounded-t-2xl bg-surface p-0 text-ink backdrop:bg-ink/40 md:m-auto md:max-w-md md:rounded-2xl";

function EditSheet({ expense, onClose }: { expense: LedgerExpense | null; onClose: () => void }) {
  const t = useTranslations("expenses");
  const tc = useTranslations("common");
  const locale = useLocale();
  const f = useFormat();
  const ref = useDialog(!!expense);
  const { remove } = useExpenses();
  const { homeCurrency } = useHomeMoney();
  const online = useOnline();
  const [confirm, setConfirm] = useState(false);
  const [shownId, setShownId] = useState<string | null>(null);
  if ((expense?.id ?? null) !== shownId) {
    setShownId(expense?.id ?? null);
    setConfirm(false);
  }
  // Saved rows change on the server, so they need a connection; queued ones live on this device.
  const canChange = online || !!expense?.pending;

  return (
    <dialog ref={ref} onClose={onClose} aria-label={t("edit")} className={sheet}>
      {expense && (
        <div className="flex flex-col gap-3 p-4 pb-[calc(16px+env(safe-area-inset-bottom))]">
          <div className="flex items-center justify-between">
            <h2 className="font-display text-lg font-bold">{t("edit")}</h2>
            <button type="button" onClick={onClose} aria-label={tc("close")} className="btn btn-ghost size-11">✕</button>
          </div>
          {!canChange && <p className="rounded-xl bg-sun-tint px-3 py-2 text-sm text-sun-ink">{t("editOnline")}</p>}
          {expense.currency !== homeCurrency && (
            <p className="text-xs text-muted">
              {t("savedRate", {
                from: expense.currency,
                rate: expense.rate_to_home.toLocaleString(locale, { maximumFractionDigits: 4 }),
                to: f.currencySymbol(homeCurrency),
              })}
            </p>
          )}
          <fieldset disabled={!canChange} className="contents">
            <ExpenseForm key={expense.id} expense={expense} onDone={onClose}
              footer={
                confirm ? (
                  <div className="flex gap-2.5">
                    <button type="button" onClick={async () => { await remove(expense); onClose(); }}
                      className="btn btn-danger h-12 flex-1">{t("confirmDelete")}</button>
                    <button type="button" onClick={() => setConfirm(false)}
                      className="btn btn-soft h-12 flex-1">{tc("cancel")}</button>
                  </div>
                ) : (
                  <button type="button" onClick={() => setConfirm(true)}
                    className="btn btn-soft h-12 text-[#8F3414]">{t("delete")}</button>
                )
              } />
          </fieldset>
        </div>
      )}
    </dialog>
  );
}

/** Totals by category and by payer, and who owes whom. */
function SummarySheet({ open, onClose }: { open: boolean; onClose: () => void }) {
  const t = useTranslations("expenses");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const ref = useDialog(open);
  const { expenses, members, me, nameOf, setMyName } = useExpenses();
  const { homeMoney } = useHomeMoney();
  const online = useOnline();
  const myName = members.find((m) => m.user_id === me)?.display_name ?? "";
  const [name, setName] = useState(myName);

  const total = sumHome(expenses);
  const byCategory = CATEGORY_ORDER
    .map((c) => ({ c, sum: sumHome(expenses.filter((e) => e.category === c)) }))
    .filter((x) => x.sum > 0)
    .sort((a, b) => b.sum - a.sum);
  const [a, b] = members;
  const balance = a && b ? settle(expenses, a.user_id, b.user_id) : null;

  return (
    <dialog ref={ref} onClose={onClose} aria-label={t("summaryLabel")} className={sheet}>
      <div className="flex flex-col gap-4 p-4 pb-[calc(16px+env(safe-area-inset-bottom))]">
        <div className="flex items-center justify-between">
          <h2 className="font-display text-lg font-bold">{t("summary")}</h2>
          <button type="button" onClick={onClose} aria-label={tc("close")} className="btn btn-ghost size-11">✕</button>
        </div>

        <section aria-label={t("whoOwes")} className="rounded-xl bg-ink p-4 text-white">
          <div className="text-[13px] text-[#C9D2E0]">{t("whoOwes")}</div>
          {members.length < 2 ? (
            <div className="mt-1 font-bold">{t("needTwo")}</div>
          ) : balance ? (
            <>
              <div className="mt-1 font-bold">{t("transfer", { from: nameOf(balance.from), to: nameOf(balance.to) })}</div>
              <div className="font-display text-[28px] font-bold tabular-nums">{homeMoney(balance.amount)}</div>
            </>
          ) : (
            <div className="mt-1 font-display text-xl font-bold">{t("even")}</div>
          )}
          <div className="mt-1 text-xs text-[#C9D2E0]">{t("splitHint")}</div>
        </section>

        <section aria-label={t("byPayer")} className="flex flex-col gap-1.5">
          <h3 className="text-xs font-bold text-muted">{t("whoPaid")}</h3>
          {members.map((m, i) => {
            const mine = expenses.filter((e) => e.paid_by === m.user_id);
            const personal = sumHome(mine.filter((e) => !e.is_shared));
            return (
              <div key={m.user_id} className="flex items-center gap-2.5">
                <span className={`flex size-7 items-center justify-center rounded-full text-xs font-bold ${PAYER_TINT[i % 2]}`}>
                  {nameOf(m.user_id).slice(0, 1)}
                </span>
                <span className="flex-1">{nameOf(m.user_id)}</span>
                <span className="text-end tabular-nums">
                  <span className="block font-bold">{homeMoney(sumHome(mine))}</span>
                  {personal > 0 && <span className="block text-xs text-muted">{t("ofWhichPersonal", { amount: homeMoney(personal) })}</span>}
                </span>
              </div>
            );
          })}
        </section>

        <section aria-label={t("byCategory")} className="flex flex-col gap-2">
          <h3 className="flex justify-between text-xs font-bold text-muted">
            <span>{t("byCategory")}</span><span className="tabular-nums">{homeMoney(total)}</span>
          </h3>
          {byCategory.length === 0 && <p className="text-sm text-muted">{t("none")}</p>}
          {byCategory.map(({ c, sum }) => (
            <div key={c} className="flex flex-col gap-1">
              <div className="flex items-center gap-2 text-sm">
                <ExpenseBadge category={c} size={22} />
                <span className="flex-1">{tl(`expense.${c}`)}</span>
                <span className="font-bold tabular-nums">{homeMoney(sum)}</span>
              </div>
              <div className="h-1.5 overflow-hidden rounded-full bg-ground">
                <div className="h-full rounded-full" style={{ width: `${(sum / total) * 100}%`, background: EXPENSE_COLOR[c] }} />
              </div>
            </div>
          ))}
        </section>

        {me && (
          <form className="flex items-end gap-2" onSubmit={(e) => { e.preventDefault(); setMyName(name); }}>
            <label className="flex flex-1 flex-col gap-1">
              <span className="text-xs text-muted">{t("myName")}</span>
              <input value={name} onChange={(e) => setName(e.target.value)} maxLength={40} placeholder={t("nameExample")}
                className="h-11 rounded-xl border border-line bg-surface px-3" />
            </label>
            <button type="submit" disabled={!online || name.trim() === myName}
              className="btn btn-soft h-11 px-4">{tc("save")}</button>
          </form>
        )}
      </div>
    </dialog>
  );
}
