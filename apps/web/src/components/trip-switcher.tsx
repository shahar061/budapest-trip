"use client";

import Link from "next/link";
import { useEffect, useRef, useState } from "react";
import { useTranslations } from "next-intl";
import { signOut } from "@/app/[locale]/login/actions";
import { tripDateRange } from "@/lib/days";
import { createClient } from "@/lib/supabase/client";
import { tripPath } from "@/lib/trip-path";
import { useTripId } from "@/lib/use-trip-path";

type TripRow = { id: string; name: string; destination: string; start_date: string; end_date: string };

/**
 * Opens a short list of the user's trips, to jump between them, plus "edit this trip" and "new trip".
 * The list is read on first open with the browser client (RLS shows only the user's trips).
 * `variant="rail"` is the suitcase badge atop the desktop rail; `"title"` wraps the trip name in a header.
 */
export function TripSwitcher({ name = "", variant }: { name?: string; variant: "rail" | "title" }) {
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

  const rail = variant === "rail";
  return (
    <div ref={box} className="relative">
      <button type="button" aria-expanded={open} aria-haspopup="true" onClick={() => setOpen((o) => !o)}
        aria-label={rail ? t("open") : undefined}
        className={rail
          ? "btn size-11 rounded-2xl bg-[linear-gradient(160deg,#ffc94d_0%,#ffa30f_100%)] text-ink shadow-[inset_0_1px_0_rgb(255_255_255/0.5),0_6px_18px_-4px_rgb(255_176_32/0.6)] hover:brightness-105"
          : "flex items-center gap-1 rounded-lg text-start transition-colors hover:text-teal"}>
        {rail ? (
          <svg aria-hidden="true" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor"
            strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round">
            <path d="M4 8h16v12H4zM9 8V5h6v3M4 13h16" />
          </svg>
        ) : name}
        {!rail && (
          <svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
            strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className="shrink-0 text-muted">
            <path d="M6 9l6 6 6-6" />
          </svg>
        )}
      </button>
      {open && (
        <div className={`absolute z-30 mt-2 w-64 rounded-2xl border border-line bg-surface p-1.5 font-sans text-base font-normal text-ink shadow-float ${
          rail ? "start-full top-0 ms-2 mt-0" : "start-0 top-full"}`}>
          <p className="px-3 pb-1 pt-1.5 text-xs font-medium text-muted">{t("myTrips")}</p>
          {failed && <p className="px-3 py-2 text-sm text-muted">{tApp("offline")}</p>}
          {!trips && !failed && <p className="px-3 py-2 text-sm text-muted">{tApp("loading")}</p>}
          <ul>
            {trips?.map((trip) => (
              <li key={trip.id}>
                <Link href={tripPath(trip.id)} onClick={() => setOpen(false)}
                  aria-current={trip.id === current ? "page" : undefined}
                  className={`flex flex-col rounded-xl px-3 py-2 hover:bg-ground ${trip.id === current ? "bg-teal-tint" : ""}`}>
                  <span className="font-bold">{trip.name}</span>
                  <span className="text-xs text-muted tabular-nums">{trip.destination} · {tripDateRange(trip.start_date, trip.end_date)}</span>
                </Link>
              </li>
            ))}
          </ul>
          {current && (
            <Link href={tripPath(current, "/edit")} onClick={() => setOpen(false)}
              className="btn btn-outline mt-1 h-10 text-sm">
              {t("editTrip")}
            </Link>
          )}
          <Link href="/setup" onClick={() => setOpen(false)}
            className="btn btn-outline mt-1 h-10 text-sm">
            {t("newTrip")}
          </Link>
          <Link href="/settings" onClick={() => setOpen(false)}
            className="btn btn-outline mt-1 h-10 text-sm">
            {t("settings")}
          </Link>
          <form action={signOut}>
            <button type="submit" className="mt-1 h-10 w-full rounded-xl text-sm text-muted hover:bg-ground">
              {t("signOut")}
            </button>
          </form>
        </div>
      )}
    </div>
  );
}
