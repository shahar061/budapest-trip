"use client";

import { useTranslations } from "next-intl";
import { createContext, use, useCallback, useEffect, useMemo, useState } from "react";
import { sortStays, stayRow, type NewStay, type Stay } from "@trip/core";
import { createClient } from "@/lib/supabase/client";

type Stays = {
  /** In check-in order. */
  stays: Stay[];
  add: (input: NewStay) => Promise<Stay | null>;
  update: (id: string, input: NewStay) => Promise<boolean>;
  remove: (id: string) => Promise<void>;
  error: string | null;
};

const Ctx = createContext<Stays | null>(null);

export function useStays(): Stays {
  const v = use(Ctx);
  if (!v) throw new Error("useStays must be used inside <StaysProvider>");
  return v;
}

/** numeric columns can arrive as strings; keep price a number. */
const normalize = (s: Stay): Stay => ({ ...s, price: s.price == null ? null : Number(s.price) });

function upsert(list: Stay[], row: Stay): Stay[] {
  const r = normalize(row);
  const i = list.findIndex((x) => x.id === r.id);
  if (i === -1) return [...list, r];
  const next = list.slice();
  next[i] = { ...next[i], ...r };
  return next;
}

/**
 * The trip's hotels on the client: writes straight to Supabase (RLS limits rows to trip members),
 * optimistic, with Realtime for the other phone's changes. Mounted for every trip screen, since the
 * schedule and map show the hotels too.
 */
export function StaysProvider({ tripId, initialStays, children }: { tripId: string; initialStays: Stay[]; children: React.ReactNode }) {
  const tc = useTranslations("common");
  const supabase = useMemo(() => createClient(), []);
  const [list, setList] = useState(() => initialStays.map(normalize));
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const filter = `trip_id=eq.${tripId}`;
    const channel = supabase
      .channel(`stays:${tripId}`)
      .on("postgres_changes", { event: "INSERT", schema: "public", table: "stays", filter }, (p) => setList((l) => upsert(l, p.new as Stay)))
      .on("postgres_changes", { event: "UPDATE", schema: "public", table: "stays", filter }, (p) => setList((l) => upsert(l, p.new as Stay)))
      // Delete events can't be filtered and carry only the primary key; removing an unknown id is a no-op.
      .on("postgres_changes", { event: "DELETE", schema: "public", table: "stays" }, (p) => {
        const id = (p.old as { id?: string }).id;
        if (id) setList((l) => l.filter((s) => s.id !== id));
      })
      .subscribe();
    return () => {
      supabase.removeChannel(channel);
    };
  }, [supabase, tripId]);

  const fail = useCallback((what: string, err: { message: string }) => {
    console.error(`${what} failed`, { tripId, error: err.message });
    setError(tc("saveFailed"));
    setTimeout(() => setError(null), 6000);
  }, [tripId, tc]);

  const stays = useMemo(() => sortStays(list), [list]);

  const value: Stays = {
    stays,
    error,
    add: async (input) => {
      const { data, error: err } = await supabase
        .from("stays").insert({ id: crypto.randomUUID(), trip_id: tripId, ...stayRow(input) }).select().single();
      if (err) {
        fail("insert stay", err);
        return null;
      }
      const row = normalize(data as Stay);
      setList((l) => upsert(l, row));
      return row;
    },
    update: async (id, input) => {
      const before = list.find((s) => s.id === id);
      if (!before) return false;
      const patch = stayRow(input);
      setList((l) => upsert(l, { ...before, ...patch }));
      const { error: err } = await supabase.from("stays").update(patch).eq("id", id);
      if (err) {
        setList((l) => upsert(l, before));
        fail("update stay", err);
        return false;
      }
      return true;
    },
    remove: async (id) => {
      const before = list.find((s) => s.id === id);
      setList((l) => l.filter((s) => s.id !== id));
      const { error: err } = await supabase.from("stays").delete().eq("id", id);
      if (err) {
        if (before) setList((l) => upsert(l, before));
        fail("delete stay", err);
      }
    },
  };

  return (
    <Ctx value={value}>
      {children}
      {error && (
        <div role="alert" className="fixed inset-x-4 bottom-24 z-50 mx-auto max-w-md rounded-xl bg-ink px-4 py-3 text-sm text-white shadow-float md:bottom-6">
          {error}
        </div>
      )}
    </Ctx>
  );
}
