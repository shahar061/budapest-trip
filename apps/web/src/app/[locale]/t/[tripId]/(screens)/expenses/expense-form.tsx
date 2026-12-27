"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useState } from "react";
import {
  EXPENSE_CATEGORIES,
  currencySymbol,
  newExpenseSchema,
  type Currency,
  type Expense,
  type ExpenseCategory,
  type NewExpense,
} from "@trip/core";
import { useExpenses } from "@/lib/expenses/store";
import { useTripData } from "@/lib/trip-data";
import { tripToday } from "@/lib/days";
import { CATEGORY_ORDER, EXPENSE_COLOR } from "./look";

/** The trip's local currency, euro and home currency (plus the edited row's, if it is another one). */
function currencyChoices(local: Currency, home: Currency, current?: Currency): Currency[] {
  return [...new Set([local, "EUR", home, ...(current ? [current] : [])])];
}

/** Today at the destination, moved into the trip's days. */
export function defaultDay(days: string[], timeZone: string): string {
  const today = tripToday(timeZone);
  if (days.length === 0) return today;
  if (today < days[0]) return days[0];
  if (today > days[days.length - 1]) return days[days.length - 1];
  return today;
}

type FormState = {
  amount: string;
  currency: Currency;
  category: ExpenseCategory;
  paidBy: string;
  spentOn: string;
  description: string;
  isShared: boolean;
  /** "" | "item:<id>" | "place:<id>" */
  link: string;
};

function initialState(expense: Expense | null, paidBy: string, day: string, currency: Currency): FormState {
  if (!expense) {
    return { amount: "", currency, category: "food", paidBy, spentOn: day, description: "", isShared: true, link: "" };
  }
  return {
    amount: String(expense.amount),
    currency: expense.currency,
    category: expense.category,
    paidBy: expense.paid_by,
    spentOn: expense.spent_on,
    description: expense.description ?? "",
    isShared: expense.is_shared,
    link: expense.itinerary_item_id ? `item:${expense.itinerary_item_id}` : expense.place_id ? `place:${expense.place_id}` : "",
  };
}

const parseAmount = (s: string) => Number(s.replace(/[,\s]/g, "").replace("٫", "."));

const seg = (on: boolean) =>
  `h-11 rounded-[9px] px-3 transition-colors ${on ? "bg-ink font-bold text-white shadow-[0_2px_6px_-1px_rgb(16_23_58/0.4)]" : "font-medium text-muted hover:bg-surface hover:text-ink"}`;

/**
 * Add or edit form. Inline on the page it starts compact (amount, currency, category, note, payer)
 * with the rest behind "more"; in the edit sheet everything shows.
 */
export function ExpenseForm({
  expense,
  compact = false,
  onDone,
  footer,
}: {
  expense: Expense | null;
  compact?: boolean;
  onDone?: () => void;
  footer?: React.ReactNode;
}) {
  const t = useTranslations("expenses");
  const tc = useTranslations("common");
  const tl = useTranslations("labels");
  const f = useFormat();
  const { members, me, nameOf, add, update } = useExpenses();
  const { days, items, places, placeById, itemsOfDay, destination } = useTripData();
  const firstPayer = me ?? members[0]?.user_id ?? "";
  const [s, setS] = useState<FormState>(() =>
    initialState(expense, firstPayer, defaultDay(days, destination.timezone), destination.localCurrency));
  const currencies = currencyChoices(destination.localCurrency, destination.homeCurrency, expense?.currency);
  const [more, setMore] = useState(!compact);
  const [busy, setBusy] = useState(false);
  const [invalid, setInvalid] = useState(false);
  const set = <K extends keyof FormState>(k: K, v: FormState[K]) => setS((p) => ({ ...p, [k]: v }));

  // A day outside the trip (an old row) still has to be selectable when editing.
  const dayOptions = days.includes(s.spentOn) ? days : [...days, s.spentOn].sort();
  const dayItems = itemsOfDay(s.spentOn);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    const [kind, id] = s.link.split(":");
    const item = kind === "item" ? items.find((i) => i.id === id) : undefined;
    const input: NewExpense = {
      amount: parseAmount(s.amount),
      currency: s.currency,
      category: s.category,
      paidBy: s.paidBy,
      spentOn: s.spentOn,
      description: s.description.trim() || undefined,
      isShared: s.isShared,
      itineraryItemId: item?.id ?? null,
      placeId: kind === "place" ? id : item?.place_id ?? null,
    };
    const parsed = newExpenseSchema.safeParse(input);
    if (!parsed.success) {
      setInvalid(true);
      return;
    }
    setInvalid(false);
    setBusy(true);
    const ok = expense ? await update(expense, parsed.data) : await add(parsed.data);
    setBusy(false);
    if (!ok) return;
    if (!expense) {
      // Keep currency, payer and day for the next quick entry.
      setS((p) => ({ ...p, amount: "", description: "", link: "", isShared: true }));
      if (compact) setMore(false);
    }
    onDone?.();
  }

  const itemName = (id: string) => {
    const it = items.find((i) => i.id === id);
    return it?.title ?? (it?.place_id ? placeById.get(it.place_id)?.name : null) ?? t("item");
  };

  return (
    <form onSubmit={submit} className="flex flex-col gap-2.5" noValidate>
      <div className="flex items-end gap-3">
        <label className="flex min-w-0 flex-1 flex-col">
          <span className="text-xs text-muted">{t("amount")}</span>
          <input type="text" inputMode="decimal" autoComplete="off" value={s.amount} placeholder="0"
            aria-invalid={invalid || undefined}
            onChange={(e) => { set("amount", e.target.value); setInvalid(false); }}
            className={`h-10 w-full border-0 border-b-2 bg-transparent p-0 font-display text-[28px] font-bold tabular-nums outline-none ${
              invalid ? "border-[#B4441C]" : "border-teal"}`} />
        </label>
        <div role="group" aria-label={t("currency")} className="flex flex-none gap-0.5 rounded-xl bg-ground p-0.5 ring-1 ring-line ring-inset">
          {currencies.map((c) => (
            <button key={c} type="button" aria-pressed={s.currency === c} aria-label={c}
              onClick={() => set("currency", c)} className={`min-w-11 px-1.5 ${seg(s.currency === c)}`}>
              {f.currencySymbol(c)}
            </button>
          ))}
        </div>
      </div>
      {invalid && <p className="text-xs text-[#8F3414]">{t("badAmount")}</p>}

      <div role="group" aria-label={t("category")} className="-mx-1 flex gap-1.5 overflow-x-auto px-1 pb-0.5">
        {CATEGORY_ORDER.map((c) => {
          const on = s.category === c;
          return (
            <button key={c} type="button" aria-pressed={on} onClick={() => set("category", c)}
              className={`chip h-11 flex-none px-3 text-[13px] ${on ? "border-2 font-bold" : ""}`}
              style={on ? { borderColor: EXPENSE_COLOR[c], color: EXPENSE_COLOR[c], background: `${EXPENSE_COLOR[c]}14` } : undefined}>
              {tl(`expense.${c}`)}
            </button>
          );
        })}
      </div>

      <input type="text" value={s.description} maxLength={300} placeholder={t("whatFor")} aria-label={t("note")}
        onChange={(e) => set("description", e.target.value)}
        className="h-11 rounded-xl border border-line bg-surface px-3" />

      {more && (
        <div className="flex flex-col gap-2.5">
          <div className="flex gap-2.5">
            <label className="flex flex-1 flex-col gap-1">
              <span className="text-xs text-muted">{t("date")}</span>
              <select value={s.spentOn} onChange={(e) => { set("spentOn", e.target.value); set("link", ""); }}
                className="h-11 rounded-xl border border-line bg-surface px-3">
                {dayOptions.map((d) => <option key={d} value={d}>{f.shortDay(d)}</option>)}
              </select>
            </label>
            <div className="flex flex-1 flex-col gap-1">
              <span className="text-xs text-muted">{t("split")}</span>
              <div role="group" aria-label={t("split")} className="flex gap-0.5 rounded-xl bg-ground p-0.5 ring-1 ring-line ring-inset">
                <button type="button" aria-pressed={s.isShared} onClick={() => set("isShared", true)}
                  className={`flex-1 text-sm ${seg(s.isShared)}`}>{t("shared")}</button>
                <button type="button" aria-pressed={!s.isShared} onClick={() => set("isShared", false)}
                  className={`flex-1 text-sm ${seg(!s.isShared)}`}>{t("personal")}</button>
              </div>
            </div>
          </div>
          <label className="flex flex-col gap-1">
            <span className="text-xs text-muted">{t("linkPlace")}</span>
            <select value={s.link} onChange={(e) => set("link", e.target.value)}
              className="h-11 rounded-xl border border-line bg-surface px-3">
              <option value="">{t("noLink")}</option>
              {dayItems.length > 0 && (
                <optgroup label={t("onDay")}>
                  {dayItems.map((i) => <option key={i.id} value={`item:${i.id}`}>{itemName(i.id)}</option>)}
                </optgroup>
              )}
              {places.length > 0 && (
                <optgroup label={t("fromPool")}>
                  {places.map((p) => <option key={p.id} value={`place:${p.id}`}>{p.name}</option>)}
                </optgroup>
              )}
              {/* Keep a link to an item of another day visible while editing. */}
              {s.link.startsWith("item:") && !dayItems.some((i) => `item:${i.id}` === s.link) && (
                <option value={s.link}>{itemName(s.link.slice(5))}</option>
              )}
            </select>
          </label>
        </div>
      )}

      <div className="flex gap-2.5">
        {members.length > 0 && (
          <div role="group" aria-label={t("whoPaid")} className="flex flex-none gap-0.5 rounded-xl bg-ground p-0.5 ring-1 ring-line ring-inset">
            {members.map((m) => (
              <button key={m.user_id} type="button" aria-pressed={s.paidBy === m.user_id}
                onClick={() => set("paidBy", m.user_id)} className={`h-12 min-w-12 max-w-28 truncate ${seg(s.paidBy === m.user_id)}`}
                title={t("paidByName", { name: nameOf(m.user_id) })}>
                {nameOf(m.user_id)}
              </button>
            ))}
          </div>
        )}
        <button type="submit" disabled={busy || !s.paidBy}
          className="btn btn-primary h-12 flex-1">
          {busy ? tc("saving") : expense ? tc("save") : tc("add")}
        </button>
      </div>

      {compact && (
        <button type="button" onClick={() => setMore((v) => !v)} aria-expanded={more}
          className="link-action self-start px-2 py-1 text-[13px]">
          {more ? t("less") : t("more")}
        </button>
      )}
      {footer}
    </form>
  );
}
