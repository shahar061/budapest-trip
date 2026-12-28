"use client";

import { dayColor } from "@trip/core";
import { useTripData } from "@/lib/trip-data";
import { useFormat } from "@/lib/trip-format";
import { PickMenu } from "./pick-menu";

/** Opens the trip's days, each with its number, color and how much is on it. */
export function DayPicker({ value, onPick, label, className, children }: {
  value?: string;
  onPick: (day: string) => void;
  label: string;
  className: string;
  children: React.ReactNode;
}) {
  const f = useFormat();
  const { days, itemsOfDay } = useTripData();
  return (
    <PickMenu label={label} value={value} onPick={onPick} width={250} className={className}
      options={days.map((day, i) => {
        const count = itemsOfDay(day).length;
        return {
          value: day,
          label: f.longWeekday(day),
          hint: count ? f.items(count) : undefined,
          lead: <span className="w-7 shrink-0 font-title text-xl font-extrabold tabular-nums" style={{ color: dayColor(i) }}>{f.dayLabel(day).day}</span>,
        };
      })}>
      {children}
    </PickMenu>
  );
}
