"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { useTranslations } from "next-intl";
import { signOut } from "@/app/[locale]/login/actions";
import { tripDateRange } from "@/lib/days";
import { createClient } from "@/lib/supabase/client";
import { tripPath } from "@/lib/trip-path";
import { useTripId } from "@/lib/use-trip-path";

const ROW = "flex min-h-11 items-center rounded-xl px-3 text-[15px] font-medium hover:bg-ground";

type TripRow = { id: string; name: string; destination: string; start_date: string; end_date: string };

/**
 * Opens a short list of the user's trips, to jump between them, plus "edit this trip" and "new trip".
 * The list is read on first open with the browser client (RLS shows only the user's trips).
 * `variant="bar"` is the "My trips" link over the desktop header's photo; `"title"` wraps the trip name in a header.
 */
export function TripSwitcher(props: { variant: "bar" } | { variant: "title"; name: string }) {
  const current = useTripId();
  const t = useTranslations("tripSwitcher");
  const tApp = useTranslations("app");
  const [open, setOpen] = useState(false);
  const [trips, setTrips] = useState<TripRow[] | null>(null);
  const [failed, setFailed] = useState(false);
  const box = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!open || trips) return;
    let live = true;
    createClient()
      .from("trips")
      .select("id, name, destination, start_date, end_date")
      .order("start_date", { ascending: false })
      .then(({ data, error }) => {
        if (!live) return;
        if (error) {
          console.error("list trips failed", { error: error.message });
          setFailed(true);
        } else {
          setFailed(false);
          setTrips(data ?? []);
        }
      });
    return () => {
      live = false;
    };
  }, [open, trips]);

  useEffect(() => {
    if (!open) return;
    const onDown = (e: PointerEvent) => {
      if (!box.current?.contains(e.target as Node)) setOpen(false);
    };
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen(false);
    document.addEventListener("pointerdown", onDown);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("pointerdown", onDown);
      document.removeEventListener("keydown", onKey);
    };
  }, [open]);

  const bar = props.variant === "bar";
  return (
    <div ref={box} className="relative">
      <button type="button" aria-expanded={open} aria-haspopup="true" onClick={() => setOpen((o) => !o)}
        className={`flex items-center gap-1.5 text-start transition-colors ${bar ? "min-h-11 rounded-full px-3 font-medium text-white hover:bg-white/15" : "rounded-lg hover:text-accent"}`}>
        {props.variant === "bar" ? t("myTrips") : props.name}
        <svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
          strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={`shrink-0 ${bar ? "" : "text-muted"}`}>
          <path d="M6 9l6 6 6-6" />
        </svg>
      </button>
      {open && (
        <div className={`absolute ${bar ? "end-0" : "start-0"} top-full z-30 mt-2 w-64 rounded-2xl border border-line bg-surface p-1.5 font-sans text-base font-normal text-ink shadow-float`}>
          <p className="px-3 pb-1 pt-1.5 text-xs font-medium text-muted">{t("myTrips")}</p>
          {failed && <p className="px-3 py-2 text-sm text-muted">{tApp("offline")}</p>}
          {!trips && !failed && <p className="px-3 py-2 text-sm text-muted">{tApp("loading")}</p>}
          <ul>
            {trips?.map((trip) => (
              <li key={trip.id}>
                <Link href={tripPath(trip.id)} onClick={() => setOpen(false)}
                  aria-current={trip.id === current ? "page" : undefined}
                  className={`flex flex-col rounded-xl px-3 py-2 hover:bg-ground ${trip.id === current ? "bg-accent-tint" : ""}`}>
                  <span className="font-bold">{trip.name}</span>
                  <span className="text-xs text-muted tabular-nums">{trip.destination} · {tripDateRange(trip.start_date, trip.end_date)}</span>
                </Link>
              </li>
            ))}
          </ul>
          <div className="mt-1 border-t border-line pt-1">
            {current && (
              <Link href={tripPath(current, "/edit")} onClick={() => setOpen(false)}
                className={ROW}>
                {t("editTrip")}
              </Link>
            )}
            <Link href="/setup" onClick={() => setOpen(false)}
              className={ROW}>
              {t("newTrip")}
            </Link>
            <Link href="/settings" onClick={() => setOpen(false)}
              className={ROW}>
              {t("settings")}
            </Link>
            <form action={signOut}>
              <button type="submit" className={`${ROW} w-full text-muted`}>
                {t("signOut")}
              </button>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
