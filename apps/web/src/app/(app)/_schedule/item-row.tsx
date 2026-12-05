"use client";

import { useSortable } from "@dnd-kit/sortable";
import { CSS } from "@dnd-kit/utilities";
import { ITEM_KINDS, PLACE_CATEGORIES, type ItineraryItem, type Place } from "@trip/core";

const DURATIONS = [15, 30, 45, 60, 90, 120, 180, 240];

export function formatDuration(min: number): string {
  if (min < 60) return `${min} דק׳`;
  const h = Math.floor(min / 60);
  const m = min % 60;
  return m ? `${h}:${String(m).padStart(2, "0")} ש׳` : `${h} ש׳`;
}

export function itemTitle(item: ItineraryItem, place: Place | undefined): string {
  return place?.name ?? item.title ?? "מקום שנמחק";
}

export function itemSubtitle(item: ItineraryItem, place: Place | undefined): string {
  if (item.kind === "place") return place ? PLACE_CATEGORIES[place.category] : "";
  return ITEM_KINDS[item.kind];
}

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
  const { attributes, listeners, setNodeRef, setActivatorNodeRef, transform, transition, isDragging } =
    useSortable({ id: props.item.id, data: { type: "item" } });
  return (
    <li ref={setNodeRef} style={{ transform: CSS.Translate.toString(transform), transition }}
      className={`list-none ${isDragging ? "relative z-10 opacity-60" : ""}`}>
      <ItemRow {...props} handle={
        <button ref={setActivatorNodeRef} type="button" {...attributes} {...listeners}
          aria-label={`גרירה של ${itemTitle(props.item, props.place)}`}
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
  const title = itemTitle(item, place);
  return (
    <div className="flex items-stretch gap-2 rounded-xl border border-line bg-surface p-2.5">
      {handle}
      <span aria-hidden="true" className="flex size-7 shrink-0 items-center justify-center self-center rounded-full text-[13px] font-bold text-white"
        style={{ background: item.kind === "place" ? color : "#55627A" }}>
        {item.kind === "place" ? n : "•"}
      </span>
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <div className="flex items-baseline justify-between gap-2">
          <span className="truncate font-medium">{title}</span>
          <span className="shrink-0 text-[11px] text-muted">{itemSubtitle(item, place)}</span>
        </div>
        <div className="flex flex-wrap items-center gap-1.5 text-xs">
          <input type="time" aria-label={`שעה של ${title}`} value={item.start_time?.slice(0, 5) ?? ""}
            onChange={(e) => onUpdate({ start_time: e.target.value || null })}
            className="h-8 rounded-lg border border-line bg-surface px-1.5 tabular-nums" />
          <select aria-label={`משך של ${title}`} value={item.duration_minutes ?? ""}
            onChange={(e) => onUpdate({ duration_minutes: e.target.value ? Number(e.target.value) : null })}
            className="h-8 rounded-lg border border-line bg-surface px-1.5">
            <option value="">משך</option>
            {DURATIONS.map((d) => <option key={d} value={d}>{formatDuration(d)}</option>)}
          </select>
          <button type="button" onClick={onDelete} aria-label={`הסרה של ${title} מהיום`}
            className="ms-auto h-8 rounded-lg px-2 text-muted hover:text-[#8F3414]">הסרה</button>
        </div>
        {item.notes && <p className="text-xs text-muted">{item.notes}</p>}
      </div>
    </div>
  );
}
