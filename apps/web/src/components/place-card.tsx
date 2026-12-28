import { useTranslations } from "next-intl";
import type { Place } from "@trip/core";

export const CATEGORY_TINT: Record<string, string> = {
  food: "bg-[#FDECE4] text-[#8F3414]",
  baths: "bg-[#E3EEFA] text-[#1F4C85]",
  sight: "bg-[#EEE8F7] text-[#4E3487]",
  market: "bg-sun-tint text-sun-ink",
  shopping: "bg-[#F7E6F0] text-[#7A2360]",
  nightlife: "bg-[#E6E8F2] text-[#263759]",
  other: "bg-ground text-muted",
};

/** Category + source tags and the short facts of a place. */
export function PlaceSummary({ place, compact = false }: { place: Place; compact?: boolean }) {
  const t = useTranslations("pool");
  const tl = useTranslations("labels");
  return (
    <div className="flex min-w-0 flex-col gap-1">
      <div className="flex flex-wrap items-center gap-1.5">
        <span className={`rounded-full px-2 py-0.5 text-[11px] font-medium ${CATEGORY_TINT[place.category]}`}>
          {tl(`category.${place.category}`)}
        </span>
        <span className="rounded-full border border-line px-2 py-0.5 text-[11px] text-muted">{tl(`source.${place.source}`)}</span>
      </div>
      <h3 className="truncate font-display text-[15px] font-bold">{place.name}</h3>
      {!compact && (
        <>
          {place.address && <p className="truncate text-xs text-muted">{place.address}</p>}
          {(place.opening_hours?.text || place.price) && (
            <p className="text-xs text-muted">
              {[place.opening_hours?.text, place.price].filter(Boolean).join(" · ")}
            </p>
          )}
          {place.notes && <p className="line-clamp-2 text-[13px] text-ink/80">{place.notes}</p>}
          {place.url && (
            <a href={place.url} target="_blank" rel="noreferrer" className="w-fit text-xs font-medium text-accent underline">{t("link")}</a>
          )}
        </>
      )}
    </div>
  );
}
