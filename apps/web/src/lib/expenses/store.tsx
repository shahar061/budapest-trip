"use client";

import { useTranslations } from "next-intl";
import { createContext, use, useCallback, useEffect, useMemo, useRef, useState, useSyncExternalStore } from "react";
import { RATE_CURRENCIES, type Currency, type Expense, type NewExpense, type RatesToHome } from "@trip/core";
import { createClient } from "@/lib/supabase/client";
import { tripToday } from "@/lib/days";
import { useTripData } from "@/lib/trip-data";
import { warmPages } from "@/lib/offline/docs-cache";
import { tripPath } from "@/lib/trip-path";
import { useOnline } from "@/lib/offline/use-online";
import type { Member } from "@/lib/trip";
import { ratesFor } from "@/lib/expenses/actions";

/** An expense as the screen shows it; `pending` ones were added offline and wait in this device's queue. */
export type LedgerExpense = Expense & { pending?: boolean };

type Expenses = {
  expenses: LedgerExpense[];
  members: Member[];
  me: string | null;
  nameOf: (userId: string) => string;
  add: (input: NewExpense) => Promise<boolean>;
  update: (expense: LedgerExpense, input: NewExpense) => Promise<boolean>;
  remove: (expense: LedgerExpense) => Promise<void>;
  setMyName: (name: string) => Promise<void>;
  error: string | null;
  clearError: () => void;
};

const Ctx = createContext<Expenses | null>(null);

export function useExpenses(): Expenses {
  const v = use(Ctx);
  if (!v) throw new Error("useExpenses must be used inside <ExpensesProvider>");
  return v;
}

/** numeric columns can arrive as strings (Realtime); keep them numbers. */
const normalize = (row: Expense): Expense => ({ ...row, amount: Number(row.amount), rate_to_home: Number(row.rate_to_home) });

function upsert(list: Expense[], row: Expense): Expense[] {
  const r = normalize(row);
  const i = list.findIndex((x) => x.id === r.id);
  if (i === -1) return [...list, r];
  const next = list.slice();
  next[i] = { ...next[i], ...r };
  return next;
}

/** Rates per home currency and day: `${home}|${day}`. */
const RATES_KEY = "trip-rates-v2";
/** Before trips had their own home currency: rates per day, always to ILS. */
const RATES_KEY_V1 = "trip-rates-v1";

/** The saved rates, carrying over rates saved before the v2 key so they still work offline. */
function readRateBook(): Record<string, RatesToHome> {
  const book = readJson<Record<string, RatesToHome> | null>(RATES_KEY, null);
  if (book) return book;
  const old = readJson<Record<string, RatesToHome>>(RATES_KEY_V1, {});
  const moved = Object.fromEntries(Object.entries(old).map(([day, r]) => [`ILS|${day}`, r]));
  writeJson(RATES_KEY, moved);
  return moved;
}
const queueKey = (tripId: string) => `trip-expense-queue-v1:${tripId}`;

function readJson<T>(key: string, fallback: T): T {
  try {
    const raw = localStorage.getItem(key);
    return raw ? (JSON.parse(raw) as T) : fallback;
  } catch {
    return fallback;
  }
}

const writeJson = (key: string, value: unknown) => {
  try {
    localStorage.setItem(key, JSON.stringify(value));
  } catch {
    /* storage full or blocked: the in-memory copy still works */
  }
};

/** Expenses added offline on this device, per trip, mirrored in localStorage. */
const EMPTY: Expense[] = [];
const queues = new Map<string, Expense[]>();
const queueSubs = new Set<() => void>();
const subscribeQueue = (cb: () => void) => {
  queueSubs.add(cb);
  return () => queueSubs.delete(cb);
};
function getQueue(tripId: string): Expense[] {
  if (!queues.has(tripId)) queues.set(tripId, readJson<Expense[]>(queueKey(tripId), []));
  return queues.get(tripId)!;
}
function setQueue(tripId: string, next: Expense[]) {
  writeJson(queueKey(tripId), next);
  queues.set(tripId, next);
  queueSubs.forEach((cb) => cb());
}

/** Rates already looked up on this device, by the day asked for. Also the offline fallback. */
type RateBook = Record<string, RatesToHome>;

/** A network failure (as opposed to the server refusing the row), so the expense can wait in the queue. */
const isNetworkError = (msg: string) => /fetch|network|load failed/i.test(msg);

function rowOf(tripId: string, id: string, input: NewExpense, rate: number, createdAt: string, stayId: string | null = null): Expense {
  return {
    id,
    trip_id: tripId,
    amount: input.amount,
    currency: input.currency,
    rate_to_home: rate,
    category: input.category,
    description: input.description || null,
    paid_by: input.paidBy,
    spent_on: input.spentOn,
    place_id: input.placeId,
    itinerary_item_id: input.itineraryItemId,
    stay_id: input.stayId !== undefined ? input.stayId : stayId,
    is_shared: input.isShared,
    created_at: createdAt,
  };
}

/**
 * The trip's expenses on the client: optimistic writes straight to Supabase (RLS limits rows to trip
 * members), Realtime for the other phone's changes, and a small localStorage queue for expenses added
 * with no connection. Each row stores the exchange rate of its day, so totals never drift.
 */
export function ExpensesProvider({
  tripId,
  initialExpenses,
  members: initialMembers,
  me,
  children,
}: {
  tripId: string;
  initialExpenses: Expense[];
  members: Member[];
  me: string | null;
  children: React.ReactNode;
}) {
  const t = useTranslations("expenses");
  const tc = useTranslations("common");
  const supabase = useMemo(() => createClient(), []);
  const online = useOnline();
  const { destination } = useTripData();
  const { timezone, homeCurrency, localCurrency } = destination;
  const [expenses, setExpenses] = useState(() => initialExpenses.map(normalize));
  const queue = useSyncExternalStore(subscribeQueue, () => getQueue(tripId), () => EMPTY);
  const [members, setMembers] = useState(initialMembers);
  const [error, setError] = useState<string | null>(null);
  const flushing = useRef(false);

  const fail = useCallback((what: string, err: { message: string }, msg = tc("actionFailed")) => {
    console.error(`${what} failed`, { tripId, error: err.message });
    setError(msg);
  }, [tripId, tc]);

  // Keep the offline copy of this page current after any change, from either phone.
  const warmTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const warmSoon = useCallback(() => {
    if (warmTimer.current) clearTimeout(warmTimer.current);
    warmTimer.current = setTimeout(() => warmPages([tripPath(tripId, "/expenses")]), 1500);
  }, [tripId]);

  useEffect(() => {
    const filter = `trip_id=eq.${tripId}`;
    const channel = supabase
      .channel(`expenses:${tripId}`)
      .on("postgres_changes", { event: "INSERT", schema: "public", table: "expenses", filter }, (p) => {
        setExpenses((l) => upsert(l, p.new as Expense));
        warmSoon();
      })
      .on("postgres_changes", { event: "UPDATE", schema: "public", table: "expenses", filter }, (p) => {
        setExpenses((l) => upsert(l, p.new as Expense));
        warmSoon();
      })
      // Delete events can't be filtered and carry only the primary key; removing an unknown id is a no-op.
      .on("postgres_changes", { event: "DELETE", schema: "public", table: "expenses" }, (p) => {
        const id = (p.old as { id?: string }).id;
        if (id) setExpenses((l) => l.filter((e) => e.id !== id));
        warmSoon();
      })
      .subscribe();
    return () => {
      supabase.removeChannel(channel);
    };
  }, [supabase, tripId, warmSoon]);

  const saveQueue = useCallback((next: Expense[]) => setQueue(tripId, next), [tripId]);

  // Send queued expenses once the connection is back. Upsert by id, so a retry never duplicates.
  useEffect(() => {
    if (!online || queue.length === 0 || flushing.current) return;
    flushing.current = true;
    (async () => {
      let left = queue;
      for (const row of queue) {
        const { data, error: err } = await supabase.from("expenses").upsert(row).select().single();
        if (err) {
          if (!isNetworkError(err.message)) {
            left = left.filter((r) => r.id !== row.id);
            fail("send queued expense", err, t("queuedFailed"));
          }
          continue;
        }
        left = left.filter((r) => r.id !== row.id);
        setExpenses((l) => upsert(l, data as Expense));
      }
      flushing.current = false;
      // Leave the state alone when nothing went through, or this effect would retry in a loop.
      if (left.length !== queue.length) {
        saveQueue(left);
        warmSoon();
      }
    })();
  }, [online, queue, supabase, saveQueue, fail, warmSoon, t]);

  /**
   * Home-currency units per unit of `currency` on `date`. Falls back to the newest rate this device
   * saw for the same home currency when offline.
   */
  const rateOf = useCallback(async (currency: Currency, date: string): Promise<number | null> => {
    if (currency === homeCurrency) return 1;
    const today = tripToday(timezone);
    const day = date > today ? today : date;
    const key = `${homeCurrency}|${day}`;
    if (!RATE_CURRENCIES.includes(currency) || !RATE_CURRENCIES.includes(homeCurrency)) return null;
    const book: RateBook = readRateBook();
    const known = book[key]?.rates[currency];
    if (known) return known;
    const wanted = [...new Set([localCurrency, "EUR", currency])].filter((c) => RATE_CURRENCIES.includes(c));
    const fresh = navigator.onLine ? await ratesFor(day, homeCurrency, wanted).catch(() => null) : null;
    if (fresh) {
      writeJson(RATES_KEY, { ...book, [key]: { ...fresh, rates: { ...book[key]?.rates, ...fresh.rates } } });
      if (fresh.rates[currency]) return fresh.rates[currency];
    }
    const newest = Object.keys(book)
      .filter((k) => k.startsWith(`${homeCurrency}|`) && book[k].rates[currency])
      .sort()
      .pop();
    return newest ? book[newest].rates[currency] : null;
  }, [homeCurrency, localCurrency, timezone]);

  const nameOf = useCallback((userId: string) => {
    const m = members.find((x) => x.user_id === userId);
    if (m?.display_name) return m.display_name;
    return userId === me ? t("me") : t("partner");
  }, [members, me, t]);

  const ledger = useMemo<LedgerExpense[]>(() => {
    const ids = new Set(expenses.map((e) => e.id));
    return [...expenses, ...queue.filter((q) => !ids.has(q.id)).map((q) => ({ ...q, pending: true }))];
  }, [expenses, queue]);

  const value: Expenses = {
    expenses: ledger,
    members,
    me,
    nameOf,
    error,
    clearError: () => setError(null),

    add: async (input) => {
      const rate = await rateOf(input.currency, input.spentOn);
      if (!rate) {
        setError(t("noRateOnce"));
        return false;
      }
      const row = rowOf(tripId, crypto.randomUUID(), input, rate, new Date().toISOString());
      const queueIt = () => saveQueue([...getQueue(tripId), row]);
      if (!navigator.onLine) {
        queueIt();
        return true;
      }
      setExpenses((l) => upsert(l, row));
      const { data, error: err } = await supabase.from("expenses").insert(row).select().single();
      if (err) {
        setExpenses((l) => l.filter((e) => e.id !== row.id));
        if (isNetworkError(err.message)) {
          queueIt();
          return true;
        }
        fail("insert expense", err, t("notSaved"));
        return false;
      }
      setExpenses((l) => upsert(l, data as Expense));
      warmSoon();
      return true;
    },

    update: async (expense, input) => {
      const sameRate = input.currency === expense.currency && input.spentOn === expense.spent_on;
      const rate = sameRate ? expense.rate_to_home : await rateOf(input.currency, input.spentOn);
      if (!rate) {
        setError(t("noRate"));
        return false;
      }
      const row = rowOf(tripId, expense.id, input, rate, expense.created_at, expense.stay_id);
      if (expense.pending) {
        saveQueue(getQueue(tripId).map((q) => (q.id === row.id ? row : q)));
        return true;
      }
      setExpenses((l) => upsert(l, row));
      const { error: err } = await supabase.from("expenses").update({
        amount: row.amount,
        currency: row.currency,
        rate_to_home: row.rate_to_home,
        category: row.category,
        description: row.description,
        paid_by: row.paid_by,
        spent_on: row.spent_on,
        place_id: row.place_id,
        itinerary_item_id: row.itinerary_item_id,
        stay_id: row.stay_id,
        is_shared: row.is_shared,
      }).eq("id", expense.id);
      if (err) {
        setExpenses((l) => upsert(l, expense));
        fail("update expense", err);
        return false;
      }
      warmSoon();
      return true;
    },

    remove: async (expense) => {
      if (expense.pending) {
        saveQueue(getQueue(tripId).filter((q) => q.id !== expense.id));
        return;
      }
      setExpenses((l) => l.filter((e) => e.id !== expense.id));
      const { error: err } = await supabase.from("expenses").delete().eq("id", expense.id);
      if (err) {
        setExpenses((l) => upsert(l, expense));
        return fail("delete expense", err);
      }
      warmSoon();
    },

    setMyName: async (name) => {
      if (!me) return;
      const display = name.trim().slice(0, 40) || null;
      const before = members;
      setMembers((l) => l.map((m) => (m.user_id === me ? { ...m, display_name: display } : m)));
      const { error: err } = await supabase
        .from("trip_members").update({ display_name: display }).eq("trip_id", tripId).eq("user_id", me);
      if (err) {
        setMembers(before);
        return fail("update display name", err, err.message.includes("name not allowed") ? tc("nameNotAllowed") : undefined);
      }
      warmSoon();
    },
  };

  return (
    <Ctx value={value}>
      {children}
      {error && (
        <div role="alert" className="fixed inset-x-4 bottom-24 z-50 mx-auto flex max-w-md items-center justify-between gap-3 rounded-xl bg-ink px-4 py-3 text-sm text-white shadow-float md:bottom-6">
          {error}
          <button type="button" onClick={() => setError(null)} className="font-bold text-sun">{tc("close")}</button>
        </div>
      )}
    </Ctx>
  );
}
