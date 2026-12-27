import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import type { Metadata } from "next";
import { Suspense } from "react";
import { dayColor, type Place } from "@trip/core";
import { ItemBadge } from "@/components/category-icon";
import { getLocale, getTranslations } from "next-intl/server";
import { tripDateRange } from "@/lib/days";
import { tripFormat } from "@/lib/trip-format";
import { buildTimeline, fmtClock, legBetween, type TimelineEntry } from "@/lib/timeline";
import { findTrip, getTrip, getTripData, tripDays } from "@/lib/trip";
import { PrintToolbar } from "./print-toolbar";

// Chrome and Safari offer the document title as the PDF's file name, so it names the trip and
// skips the app-name suffix.
export async function generateMetadata({ params }: PageProps<"/[locale]/t/[tripId]/print">): Promise<Metadata> {
  const trip = await findTrip((await params).tripId);
  const t = await getTranslations("print");
  return { title: { absolute: trip ? t("docTitle", { name: trip.name }) : t("docTitleBare") } };
}

/** A4 print layout of the whole trip, one section per day. Saved as PDF through the browser's print dialog. */
export default function PrintPage({ params }: PageProps<"/[locale]/t/[tripId]/print">) {
  const tc = useTranslations("common");
  const f = useFormat();
  return (
    <main className="print-page mx-auto flex max-w-[210mm] flex-col gap-4 p-4 md:py-8">
      {/* The toolbar's back link reads the trip id from the URL, so it waits with the page. */}
      <Suspense fallback={<p className="p-8 text-center text-muted">{tc("loading")}</p>}>
        <PrintToolbar />
        <PrintableTrip params={params} />
      </Suspense>
    </main>
  );
}

async function PrintableTrip({ params }: { params: Promise<{ tripId: string }> }) {
  const trip = await getTrip((await params).tripId);
  const { places, items } = await getTripData(trip.id);
  const days = tripDays(trip);
  const tt = await getTranslations("timeline");
  const f = tripFormat(await getTranslations("format"), await getTranslations("labels"), await getLocale());
  const placeById = new Map<string, Place>(places.map((p) => [p.id, p]));
  const timeline = buildTimeline(days, items, placeById);

  return (
    <article className="paper flex flex-col gap-6 rounded-2xl bg-surface p-6 shadow-sm md:p-10">
      <header className="flex items-end justify-between gap-4 border-b-2 border-ink pb-3">
        <div>
          <h1 className="font-display text-2xl font-bold">{trip.name}</h1>
          <p className="text-sm text-muted tabular-nums">
            {tripDateRange(days[0], days[days.length - 1])} · {f.days(days.length)}
          </p>
        </div>
        <span className="print-exact flex size-10 items-center justify-center rounded-xl bg-sun font-display text-lg font-bold text-ink">ב</span>
      </header>

      {timeline.map((d, i) => {
        const l = f.dayLabel(d.day);
        const count = d.timed.length + d.anytime.length;
        return (
          <section key={d.day} className="print-day flex flex-col gap-2">
            <h2 className="print-keep flex items-center gap-2 border-b border-line pb-1.5">
              <span className="print-exact rounded-full px-2.5 py-0.5 text-xs font-bold text-white" style={{ background: dayColor(i) }}>
                {f.weekday(d.day)}
              </span>
              <span className="font-display text-lg font-bold tabular-nums">{l.full}</span>
              <span className="ms-auto text-xs text-muted">{count ? f.items(count) : tt("freeDay")}</span>
            </h2>
            {d.timed.length > 0 && (
              <ol className="flex flex-col">
                {d.timed.map((e, j) => {
                  const prev = d.timed[j - 1];
                  const leg = prev ? legBetween(prev.place, e.place) : null;
                  return (
                    <li key={e.item.id} className="list-none">
                      {leg && <p className="print-keep py-0.5 ps-[4.75rem] text-[11px] text-muted">↓ {f.leg(leg)}</p>}
                      <PrintRow entry={e} />
                    </li>
                  );
                })}
              </ol>
            )}
            {d.anytime.length > 0 && (
              <div className="flex flex-col">
                <h3 className="print-keep pt-1 text-xs font-bold text-muted">{tt("anytime")}</h3>
                <ol className="flex flex-col">
                  {d.anytime.map((e) => <li key={e.item.id} className="list-none"><PrintRow entry={e} /></li>)}
                </ol>
              </div>
            )}
          </section>
        );
      })}
    </article>
  );
}

function PrintRow({ entry }: { entry: TimelineEntry }) {
  const t = useTranslations("print");
  const f = useFormat();
  const { item, place } = entry;
  return (
    <div className="print-item flex items-start gap-3 border-b border-line/60 py-2 last:border-b-0">
      <div className="flex w-12 shrink-0 flex-col text-sm tabular-nums">
        {entry.start !== null ? (
          <>
            <span className="font-bold">{fmtClock(entry.start)}</span>
            {entry.end !== null && <span className="text-xs text-muted">{fmtClock(entry.end)}</span>}
          </>
        ) : (
          <span className="text-xs text-muted">—</span>
        )}
      </div>
      <ItemBadge item={item} place={place} size={22} />
      <div className="flex min-w-0 flex-1 flex-col gap-0.5">
        <div className="flex items-baseline justify-between gap-2">
          <span className="font-medium">{f.itemTitle(item, place)}</span>
          <span className="shrink-0 text-[11px] text-muted">
            {f.itemLabel(item, place)}{item.duration_minutes ? ` · ${f.duration(item.duration_minutes)}` : ""}
          </span>
        </div>
        {place?.address && <span className="text-xs text-muted">{place.address}</span>}
        {place?.opening_hours?.text && <span className="text-xs text-muted">{t("hours", { hours: place.opening_hours.text })}</span>}
        {item.notes && <p className="whitespace-pre-line text-xs">{item.notes}</p>}
      </div>
    </div>
  );
}
