"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { Select } from "@/components/pick-menu";
import { useSortable } from "@dnd-kit/sortable";
import { CSS } from "@dnd-kit/utilities";
import type { ItineraryItem, Place } from "@trip/core";

const DURATIONS = [15, 30, 45, 60, 90, 120, 180, 240];

type RowProps = {
  item: ItineraryItem;
  n: number;
  color: string;
  place: Place | undefined;
  onUpdate: (patch: Partial<ItineraryItem>) => void;
  onDelete: () => void;
};

/** One numbered stop of the day: drag handle, time, duration, title. */
export function SortableItemRow(props: RowProps) {
  const t = useTranslations("schedule");
  const f = useFormat();
  const { attributes, listeners, setNodeRef, setActivatorNodeRef, transform, transition, isDragging } =
    useSortable({ id: props.item.id, data: { type: "item" } });
  return (
    <li ref={setNodeRef} style={{ transform: CSS.Translate.toString(transform), transition }}
      className={`list-none ${isDragging ? "relative z-10 opacity-60" : ""}`}>
      <ItemRow {...props} handle={
        <button ref={setActivatorNodeRef} type="button" {...attributes} {...listeners}
          aria-label={t("drag", { title: f.itemTitle(props.item, props.place) })}
          className="flex w-6 shrink-0 cursor-grab touch-none items-center justify-center text-muted active:cursor-grabbing">
          <svg aria-hidden="true" width="12" height="18" viewBox="0 0 12 18" fill="currentColor">
            {[3, 9, 15].flatMap((y) => [<circle key={`a${y}`} cx="3" cy={y} r="1.6" />, <circle key={`b${y}`} cx="9" cy={y} r="1.6" />])}
          </svg>
        </button>
      } />
    </li>
  );
}

export function ItemRow({ item, n, color, place, onUpdate, onDelete, handle }: RowProps & { handle?: React.ReactNode }) {
  const f = useFormat();
  const title = f.itemTitle(item, place);
  return (
    <div className="flex items-stretch gap-2 rounded-xl border border-line bg-surface shadow-card p-2.5">
      {handle}
      <span aria-hidden="true" className="flex size-7 shrink-0 items-center justify-center self-center rounded-full text-[13px] font-bold text-white"
        style={{ background: item.kind === "place" ? color : "#55627A" }}>
        {item.kind === "place" ? n : "•"}
      </span>
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <div className="flex items-baseline justify-between gap-2">
          <span className="truncate font-medium">{title}</span>
          <span className="shrink-0 text-[11px] text-muted">{f.itemLabel(item, place)}</span>
        </div>
        <ItemFields item={item} title={title} onUpdate={onUpdate} onDelete={onDelete} />
        {item.notes && <p className="text-xs text-muted">{item.notes}</p>}
      </div>
    </div>
  );
}

/** Time, length and removal of a stop. */
export function ItemFields({ item, title, onUpdate, onDelete }: Pick<RowProps, "item" | "onUpdate" | "onDelete"> & { title: string }) {
  const t = useTranslations("schedule");
  const f = useFormat();
  // A length set in the phone app may not be one of the usual ones.
  const own = item.duration_minutes;
  const lengths = own && !DURATIONS.includes(own) ? [...DURATIONS, own].sort((a, b) => a - b) : DURATIONS;
  return (
    <div className="flex flex-wrap items-center gap-1.5 text-xs">
      <input type="time" aria-label={t("timeOf", { title })} value={item.start_time?.slice(0, 5) ?? ""}
        onChange={(e) => onUpdate({ start_time: e.target.value || null })}
        className="h-8 rounded-lg border border-line bg-surface px-1.5 tabular-nums" />
      <Select label={t("durationOf", { title })} value={item.duration_minutes ? String(item.duration_minutes) : ""}
        onChange={(v) => onUpdate({ duration_minutes: v ? Number(v) : null })}
        className="h-8 rounded-lg border border-line bg-surface px-1.5"
        options={[{ value: "", label: t("duration") }, ...lengths.map((d) => ({ value: String(d), label: f.duration(d) }))]} />
      <button type="button" onClick={onDelete} aria-label={t("removeOf", { title })}
        className="btn btn-ghost ms-auto h-8 rounded-lg px-2 text-xs hover:!text-[#8F3414]">{t("remove")}</button>
    </div>
  );
}
