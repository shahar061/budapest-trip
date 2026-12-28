import { type ItineraryItem, type Place, type PlaceCategory } from "@trip/core";

/** Solid colour per place category; the ink colours of CATEGORY_TINT in place-card.tsx. */
export const CATEGORY_COLOR: Record<PlaceCategory, string> = {
  food: "#8F3414",
  baths: "#1F4C85",
  sight: "#4E3487",
  market: "#7A5A00",
  shopping: "#7A2360",
  nightlife: "#263759",
  other: "#55627A",
};

export type IconKey = PlaceCategory | Exclude<ItineraryItem["kind"], "place">;

const PATHS: Record<IconKey, string> = {
  food: "M7 3v8M5 3v5a2 2 0 0 0 4 0V3M7 11v10M17 3c-2 2-2.5 5-2.5 8h2.5v10",
  baths: "M4 13h16v2a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5zM6 13V6a2 2 0 0 1 4 0M9 3c1 1 1 2 0 3M14 3c1 1 1 2 0 3",
  sight: "M3 21h18M5 21V10M19 21V10M9 21v-7M15 21v-7M3 10l9-6 9 6z",
  market: "M4 9l1.5-5h13L20 9M4 9v11h16V9M4 9h16M9 20v-6h6v6",
  shopping: "M6 8h12l-1 13H7zM9 8V6a3 3 0 0 1 6 0v2",
  nightlife: "M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z",
  other: "M12 21s7-6.1 7-11a7 7 0 0 0-14 0c0 4.9 7 11 7 11zM12 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z",
  flight: "M10.5 21l1.5-1.5V14l7 3v-2l-7-5V4.5a1.5 1.5 0 0 0-3 0V10l-7 5v2l7-3v5.5L10.5 21",
  lodging: "M3 19V6M3 15h18v4M21 15v-3a3 3 0 0 0-3-3h-7v6M7 12.5a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z",
  transport: "M6 4h12a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6a2 2 0 0 1 2-2zM4 11h16M8 17l-2 3M16 17l2 3M8 14h.01M16 14h.01",
  note: "M5 4h14v16H5zM9 9h6M9 13h6M9 17h3",
};

const KIND_COLOR = "#55627A";

/** Colour and icon of an item: its place's category, or its kind for flights, lodging etc. */
export function itemLook(item: ItineraryItem, place: Place | undefined): { color: string; icon: IconKey } {
  if (item.kind === "place") {
    const cat = place?.category ?? "other";
    return { color: CATEGORY_COLOR[cat], icon: cat };
  }
  return { color: KIND_COLOR, icon: item.kind };
}

export function CategoryIcon({ icon, size = 16, className }: { icon: IconKey; size?: number; className?: string }) {
  return (
    <svg aria-hidden="true" width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor"
      strokeWidth="1.9" strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d={PATHS[icon]} />
    </svg>
  );
}

/** Tile and icon colour of each kind, as on the phone app's place cards. */
const TILE: Record<PlaceCategory, string> = {
  food: "bg-[#C2183E] text-white",
  baths: "bg-accent text-white",
  sight: "bg-accent text-white",
  market: "bg-sun text-ink",
  shopping: "bg-sun text-ink",
  nightlife: "bg-ink text-sun",
  other: "bg-[#E4DDF0] text-ink",
};

/** Rounded tile with the icon of an item, or of a place that is on no day yet. */
export function LookTile({ item, place }: { item?: ItineraryItem; place: Place | undefined }) {
  const planned = item && item.kind !== "place" ? item.kind : null;
  const category = place?.category ?? "other";
  return (
    <span aria-hidden="true" className={`flex size-9 shrink-0 items-center justify-center rounded-xl ${TILE[planned ? "other" : category]}`}>
      <CategoryIcon icon={planned ?? category} size={20} />
    </span>
  );
}

/** Coloured band with the place's icon, across the top of its card. */
export function LookBand({ place }: { place: Place }) {
  return (
    <div aria-hidden="true" className={`flex h-16 shrink-0 items-center justify-center ${TILE[place.category]}`}>
      <CategoryIcon icon={place.category} size={32} />
    </div>
  );
}

/** Coloured round badge with the item's icon. */
export function ItemBadge({ item, place, size = 28 }: { item: ItineraryItem; place: Place | undefined; size?: number }) {
  const look = itemLook(item, place);
  return (
    <span aria-hidden="true" className="print-exact flex shrink-0 items-center justify-center rounded-full text-white"
      style={{ background: look.color, width: size, height: size }}>
      <CategoryIcon icon={look.icon} size={Math.round(size * 0.58)} />
    </span>
  );
}

export const WALK_ICON = "M13 4a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3zM9 22l2.5-7 2.5 2.5V22M8 11l2-4h4l2 4 3 1M10.5 7 9 14";
export const TRANSIT_ICON = "M7 3h10a3 3 0 0 1 3 3v9a3 3 0 0 1-3 3H7a3 3 0 0 1-3-3V6a3 3 0 0 1 3-3zM4 11h16M8 18l-2 3M16 18l2 3M12 3v8";
