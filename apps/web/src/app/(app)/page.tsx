import { Suspense } from "react";
import { redirect } from "next/navigation";
import { dayLabel, getCurrentTrip, tripDays } from "@/lib/trip";

export default function SchedulePage() {
  return (
    <Suspense fallback={<HeaderSkeleton />}>
      <Schedule />
    </Suspense>
  );
}

async function Schedule() {
  const trip = await getCurrentTrip();
  if (!trip) redirect("/setup");
  const days = tripDays(trip);
  const first = days[0];
  const last = dayLabel(days[days.length - 1]).full;

  return (
    <>
      <header className="flex flex-wrap items-center gap-x-5 gap-y-3 border-b border-line bg-surface px-4 py-3 md:px-5">
        <div className="flex flex-col">
          <h1 className="font-display text-xl font-bold">{trip.name}</h1>
          <span className="text-xs text-muted tabular-nums">
            {dayLabel(first).full}–{last}.{first.slice(0, 4)} · {days.length} ימים
          </span>
        </div>
        <div role="tablist" aria-label="ימי הטיול" className="flex gap-1.5 overflow-x-auto">
          {days.map((d, i) => {
            const l = dayLabel(d);
            return (
              <button key={d} role="tab" aria-selected={i === 0}
                className={`h-10 shrink-0 rounded-[10px] border px-3 text-[13px] ${
                  i === 0 ? "border-teal bg-teal font-bold text-white" : "border-line bg-surface text-muted"}`}>
                {l.weekday} {l.day}
              </button>
            );
          })}
        </div>
      </header>
      <section className="flex flex-1 flex-col items-center justify-center gap-2 p-8 text-center">
        <h2 className="font-display text-lg font-bold">הלו״ז ריק בינתיים</h2>
        <p className="max-w-sm text-muted">
          כאן ייבנה שלב 1: תכנית יומית, גרירה מהמאגר ומפה של המסלול.
        </p>
      </section>
    </>
  );
}

function HeaderSkeleton() {
  return <div className="h-16 border-b border-line bg-surface" aria-hidden="true" />;
}
