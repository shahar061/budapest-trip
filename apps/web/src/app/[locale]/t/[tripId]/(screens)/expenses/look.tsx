import { EXPENSE_CATEGORIES, type ExpenseCategory } from "@trip/core";
import { CategoryIcon, type IconKey } from "@/components/category-icon";

export const EXPENSE_COLOR: Record<ExpenseCategory, string> = {
  food: "#B4441C",
  attractions: "#33479E",
  transport: "#5B3FA0",
  shopping: "#8E2A73",
  lodging: "#0E7C74",
  other: "#55627A",
};

const ICON: Record<ExpenseCategory, IconKey> = {
  food: "food",
  attractions: "sight",
  transport: "transport",
  shopping: "shopping",
  lodging: "lodging",
  other: "note",
};

export const CATEGORY_ORDER = Object.keys(EXPENSE_CATEGORIES) as ExpenseCategory[];

/** Coloured round badge with the expense category's icon. */
export function ExpenseBadge({ category, size = 32 }: { category: ExpenseCategory; size?: number }) {
  return (
    <span aria-hidden="true" className="flex shrink-0 items-center justify-center rounded-full text-white"
      style={{ background: EXPENSE_COLOR[category], width: size, height: size }}>
      <CategoryIcon icon={ICON[category]} size={Math.round(size * 0.55)} />
    </span>
  );
}

/** Payer chip colours by member position (first member teal, second plum), as in the mockup. */
export const PAYER_TINT = [
  "bg-teal-tint text-teal-ink",
  "bg-[#F6E4F0] text-[#7A2362]",
] as const;
