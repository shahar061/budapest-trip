import { useTranslations } from "next-intl";
import type { NightRun } from "@/lib/stays/nights";
import { CategoryIcon } from "./category-icon";

/** What a ribbon says: "Hotel Parlament, 3 nights". */
export function NightPill({ run }: { run: NightRun }) {
  const t = useTranslations("stays");
  const booked = run.stays.length > 0;
  const hotels = run.stays.filter((s) => s.kind === "hotel");
  const name = hotels.length ? hotels.map((s) => s.name).join(" + ") : booked ? t("onTheWay") : t("noBed");
  const nights = run.length > 1 ? `, ${t("nightCount", { count: run.length })}` : "";
  return (
    <span title={name + nights} style={booked ? { background: run.color } : undefined}
      className={`flex h-11 w-full min-w-0 items-center gap-2.5 rounded-full px-3.5 text-[15px] font-medium ${
        booked ? "text-white" : "border-[1.5px] border-dashed border-[#C2183E]/60 text-[#C2183E]"}`}>
      <CategoryIcon icon="lodging" size={18} className={`shrink-0 ${booked ? "text-sun" : ""}`} />
      <span className="truncate"><bdi>{name}</bdi>{nights}</span>
    </span>
  );
}
