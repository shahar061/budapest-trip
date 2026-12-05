"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { EXPENSE_CATEGORIES, currencySymbol, formatMoney, settle, toHome } from "@trip/core";
import { useExpenses, type LedgerExpense } from "@/lib/expenses/store";
import { useTripData } from "@/lib/trip-data";
import { dayLabel, tripToday } from "@/lib/days";
import { useOnline } from "@/lib/offline/use-online";
import { ExpenseForm } from "./expense-form";
import { CATEGORY_ORDER, EXPENSE_COLOR, ExpenseBadge, PAYER_TINT } from "./look";

const home = (e: LedgerExpense) => toHome(e.amount, e.rate_to_home);
/** Formats an amount in the trip's home currency, rounded to whole units. */
function useHomeMoney(): { homeCurrency: string; homeMoney: (n: number) => string } {
  const { homeCurrency } = useTripData().destination;
  return { homeCurrency, homeMoney: (n: number) => formatMoney(Math.round(n), homeCurrency) };
}
const sumHome = (list: LedgerExpense[]) => list.reduce((s, e) => s + home(e), 0);

function dayTitle(iso: string, today: string): string {
  const l = dayLabel(iso);
  const date = `${l.weekday} ${l.full}`;
  if (iso === today) return `היום · ${date}`;
  const y = new Date(`${today}T00:00:00Z`);
  y.setUTCDate(y.getUTCDate() - 1);
  return iso === y.toISOString().slice(0, 10) ? `אתמול · ${date}` : date;
}

/** The expenses tab: running total, quick add, and a ledger grouped by day (newest first). */
export function ExpensesScreen() {
  const { expenses } = useExpenses();
  const { days, destination } = useTripData();
  const { homeMoney } = useHomeMoney();
  const [summaryOpen, setSummaryOpen] = useState(false);
  const [editId, setEditId] = useState<string | null>(null);
  const editing = expenses.find((e) => e.id === editId) ?? null;
  const today = tripToday(destination.timezone);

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
      <header className="flex h-14 flex-none items-center justify-between border-b border-line bg-surface px-4 md:px-5">
        <h1 className="font-display text-lg font-bold">הוצאות</h1>
        <button type="button" onClick={() => setSummaryOpen(true)}
          className="h-11 rounded-xl border border-line bg-surface px-3 text-[13px] font-medium">סיכום וחשבון</button>
      </header>

      <main className="mx-auto flex w-full max-w-2xl flex-col gap-3 px-4 py-3">
        <section aria-label="סך ההוצאות" className="flex items-end justify-between rounded-xl border border-line bg-surface px-3.5 py-3">
          <div>
            <div className="text-[13px] text-muted">סה״כ עד עכשיו</div>
            <div className="font-display text-[28px] font-bold leading-tight tabular-nums">{homeMoney(total)}</div>
          </div>
          <div className="text-end text-xs text-muted">
            <div className="tabular-nums">{expenses.length} הוצאות</div>
            {dayIndex >= 0 && <div>יום {dayIndex + 1} מתוך {days.length}</div>}
          </div>
        </section>

        <section aria-label="הוספה מהירה" className="rounded-xl border border-line bg-surface p-3.5">
          <ExpenseForm expense={null} compact />
        </section>

        {groups.length === 0 ? (
          <p className="py-8 text-center text-muted">עוד אין הוצאות. הוסיפו את הראשונה למעלה.</p>
        ) : (
          groups.map((g) => (
            <section key={g.day} aria-label={dayTitle(g.day, today)} className="flex flex-col gap-1.5">
              <h2 className="flex justify-between text-xs font-bold text-muted">
                <span>{dayTitle(g.day, today)}</span>
                <span className="tabular-nums">{homeMoney(sumHome(g.list))}</span>
              </h2>
              <ul className="overflow-hidden rounded-xl border border-line bg-surface">
                {g.list.map((e) => (
                  <li key={e.id} className="border-line not-last:border-b">
                    <ExpenseRow expense={e} onOpen={() => setEditId(e.id)} />
                  </li>
                ))}
              </ul>
            </section>
          ))
        )}
      </main>

      <SummarySheet open={summaryOpen} onClose={() => setSummaryOpen(false)} />
      <EditSheet expense={editing} onClose={() => setEditId(null)} />
    </>
  );
}

function ExpenseRow({ expense: e, onOpen }: { expense: LedgerExpense; onOpen: () => void }) {
  const { members, nameOf } = useExpenses();
  const { items, placeById } = useTripData();
  const { homeCurrency, homeMoney } = useHomeMoney();
  const linked = e.itinerary_item_id
    ? (() => {
        const it = items.find((i) => i.id === e.itinerary_item_id);
        return it?.title ?? (it?.place_id ? placeById.get(it.place_id)?.name : null);
      })()
    : e.place_id ? placeById.get(e.place_id)?.name : null;
  const sub = [EXPENSE_CATEGORIES[e.category], linked, !e.is_shared && "אישי", e.pending && "ממתין לחיבור"]
    .filter(Boolean).join(" · ");
  const payerIdx = Math.max(0, members.findIndex((m) => m.user_id === e.paid_by));
  const payer = nameOf(e.paid_by);

  return (
    <button type="button" onClick={onOpen} className="flex min-h-[54px] w-full items-center gap-2.5 px-3 py-2 text-start">
      <ExpenseBadge category={e.category} size={28} />
      <span className="min-w-0 flex-1">
        <span className="block truncate font-medium">{e.description || EXPENSE_CATEGORIES[e.category]}</span>
        <span className={`block truncate text-xs ${e.pending ? "text-sun-ink" : "text-muted"}`}>{sub}</span>
      </span>
      <span title={`שילם/ה: ${payer}`} aria-label={`שילם/ה: ${payer}`}
        className={`flex size-7 flex-none items-center justify-center rounded-full text-xs font-bold ${PAYER_TINT[payerIdx % 2]}`}>
        {payer.slice(0, 1)}
      </span>
      <span className="flex-none text-end tabular-nums">
        <span className="block font-bold">{formatMoney(e.amount, e.currency)}</span>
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
    <dialog ref={ref} onClose={onClose} aria-label="עריכת הוצאה" className={sheet}>
      {expense && (
        <div className="flex flex-col gap-3 p-4 pb-[calc(16px+env(safe-area-inset-bottom))]">
          <div className="flex items-center justify-between">
            <h2 className="font-display text-lg font-bold">עריכת הוצאה</h2>
            <button type="button" onClick={onClose} aria-label="סגירה" className="flex size-11 items-center justify-center rounded-xl text-muted">✕</button>
          </div>
          {!canChange && <p className="rounded-xl bg-sun-tint px-3 py-2 text-sm text-sun-ink">עריכה ומחיקה זמינות רק עם חיבור.</p>}
          {expense.currency !== homeCurrency && (
            <p className="text-xs text-muted">
              שער שנשמר: 1 {expense.currency} = {expense.rate_to_home.toLocaleString("he-IL", { maximumFractionDigits: 4 })} {currencySymbol(homeCurrency)}
            </p>
          )}
          <fieldset disabled={!canChange} className="contents">
            <ExpenseForm key={expense.id} expense={expense} onDone={onClose}
              footer={
                confirm ? (
                  <div className="flex gap-2.5">
                    <button type="button" onClick={async () => { await remove(expense); onClose(); }}
                      className="h-12 flex-1 rounded-xl bg-[#8F3414] font-bold text-white">כן, למחוק</button>
                    <button type="button" onClick={() => setConfirm(false)}
                      className="h-12 flex-1 rounded-xl border border-line font-medium">ביטול</button>
                  </div>
                ) : (
                  <button type="button" onClick={() => setConfirm(true)}
                    className="h-12 rounded-xl border border-line font-medium text-[#8F3414]">מחיקת ההוצאה</button>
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
    <dialog ref={ref} onClose={onClose} aria-label="סיכום הוצאות" className={sheet}>
      <div className="flex flex-col gap-4 p-4 pb-[calc(16px+env(safe-area-inset-bottom))]">
        <div className="flex items-center justify-between">
          <h2 className="font-display text-lg font-bold">סיכום</h2>
          <button type="button" onClick={onClose} aria-label="סגירה" className="flex size-11 items-center justify-center rounded-xl text-muted">✕</button>
        </div>

        <section aria-label="מי חייב למי" className="rounded-xl bg-ink p-4 text-white">
          <div className="text-[13px] text-[#C9D2E0]">מי חייב למי</div>
          {members.length < 2 ? (
            <div className="mt-1 font-bold">צריך שני חברים בטיול כדי לחשב.</div>
          ) : balance ? (
            <>
              <div className="mt-1 font-bold">{nameOf(balance.from)} מעביר/ה ל־{nameOf(balance.to)}</div>
              <div className="font-display text-[28px] font-bold tabular-nums">{homeMoney(balance.amount)}</div>
            </>
          ) : (
            <div className="mt-1 font-display text-xl font-bold">אתם מאוזנים</div>
          )}
          <div className="mt-1 text-xs text-[#C9D2E0]">הוצאות משותפות מתחלקות חצי־חצי. הוצאות אישיות לא נספרות.</div>
        </section>

        <section aria-label="לפי מי ששילם" className="flex flex-col gap-1.5">
          <h3 className="text-xs font-bold text-muted">מי שילם</h3>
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
                  {personal > 0 && <span className="block text-xs text-muted">מזה אישי {homeMoney(personal)}</span>}
                </span>
              </div>
            );
          })}
        </section>

        <section aria-label="לפי קטגוריה" className="flex flex-col gap-2">
          <h3 className="flex justify-between text-xs font-bold text-muted">
            <span>לפי קטגוריה</span><span className="tabular-nums">{homeMoney(total)}</span>
          </h3>
          {byCategory.length === 0 && <p className="text-sm text-muted">אין עדיין הוצאות.</p>}
          {byCategory.map(({ c, sum }) => (
            <div key={c} className="flex flex-col gap-1">
              <div className="flex items-center gap-2 text-sm">
                <ExpenseBadge category={c} size={22} />
                <span className="flex-1">{EXPENSE_CATEGORIES[c]}</span>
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
              <span className="text-xs text-muted">השם שלי ברשימה</span>
              <input value={name} onChange={(e) => setName(e.target.value)} maxLength={40} placeholder="למשל: שחר"
                className="h-11 rounded-xl border border-line bg-surface px-3" />
            </label>
            <button type="submit" disabled={!online || name.trim() === myName}
              className="h-11 rounded-xl border border-line px-4 font-medium disabled:opacity-40">שמירה</button>
          </form>
        )}
      </div>
    </dialog>
  );
}
