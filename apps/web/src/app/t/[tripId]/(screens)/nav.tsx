"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { TripSwitcher } from "@/components/trip-switcher";
import { useTripHref } from "@/lib/use-trip-path";

const ICONS: Record<string, string> = {
  schedule: "M3 5h18v16H3zM3 10h18M8 3v4M16 3v4",
  pool: "M12 3l2.6 5.6 6.1.7-4.5 4.2 1.2 6-5.4-3-5.4 3 1.2-6L3.3 9.3l6.1-.7z",
  stays: "M3 19V6M3 15h18v4M21 15v-3a3 3 0 0 0-3-3h-7v6M7 12.5a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z",
  map: "M12 21s7-6.1 7-11a7 7 0 0 0-14 0c0 4.9 7 11 7 11zM12 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z",
  timeline: "M4 6h10M4 12h16M4 18h7",
  expenses: "M3 6h18v13H3zM3 10h18M16 15h2",
  documents: "M7 3h7l5 5v13H7zM14 3v5h5",
  videos: "M12 3v12M7 10l5 5 5-5M4 15v5h16v-5",
};

export const NAV = [
  { href: "", label: "לו״ז", icon: "schedule", mobile: true },
  { href: "/pool", label: "מאגר", icon: "pool", mobile: true },
  { href: "/stays", label: "לינה", icon: "stays", mobile: false },
  { href: "/map", label: "מפה", icon: "map", mobile: true },
  { href: "/timeline", label: "ציר זמן", icon: "timeline", mobile: false },
  { href: "/expenses", label: "הוצאות", icon: "expenses", mobile: true },
  { href: "/documents", label: "מסמכים", icon: "documents", mobile: true },
  { href: "/videos", label: "ייבוא", icon: "videos", mobile: false },
] as const;

function Icon({ name, className }: { name: string; className?: string }) {
  return (
    <svg aria-hidden="true" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor"
      strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" className={className}>
      <path d={ICONS[name]} />
    </svg>
  );
}

/** Hrefs are relative to the trip: "" is its schedule, "/pool" its pool. */
function useActive() {
  const path = usePathname();
  const href = useTripHref();
  return (section: string) => {
    const full = href(section);
    return section === "" ? path === full : path === full || path.startsWith(`${full}/`);
  };
}

/** Desktop: navy rail on the right edge. */
export function NavRail() {
  const isActive = useActive();
  const href = useTripHref();
  return (
    <nav aria-label="ניווט ראשי" className="sticky top-0 hidden h-dvh w-[88px] shrink-0 flex-col items-center gap-1 bg-[linear-gradient(180deg,#141d48_0%,#10173a_100%)] py-4 shadow-[inset_1px_0_0_rgb(255_255_255/0.06)] md:flex">
      <div className="mb-3"><TripSwitcher variant="rail" /></div>
      {NAV.map((item) => {
        const active = isActive(item.href);
        return (
          <Link key={item.icon} href={href(item.href)} aria-current={active ? "page" : undefined}
            className={`group relative flex h-[60px] w-[72px] flex-col items-center justify-center gap-1 rounded-2xl text-xs transition-colors ${
              active ? "bg-white/10 font-bold text-white shadow-[inset_0_1px_0_rgb(255_255_255/0.08)]" : "text-[#AEB8D6] hover:bg-white/[0.06] hover:text-white"}`}>
            {active && <span aria-hidden="true" className="absolute -start-2 top-1/2 h-7 w-1 -translate-y-1/2 rounded-e-full bg-sun shadow-[0_0_12px_2px_rgb(255_176_32/0.6)]" />}
            <Icon name={item.icon} className={active ? "text-sun drop-shadow-[0_0_6px_rgb(255_176_32/0.55)]" : "transition-transform group-hover:-translate-y-px"} />
            {item.label}
          </Link>
        );
      })}
    </nav>
  );
}

/** Phone: five tabs along the bottom. Timeline, imports and lodging are reached from inside the schedule and pool. */
export function TabBar() {
  const isActive = useActive();
  const href = useTripHref();
  return (
    <nav aria-label="ניווט ראשי"
      className="fixed inset-x-0 bottom-0 z-20 flex border-t border-line/70 bg-surface/90 px-1 pb-[env(safe-area-inset-bottom)] shadow-[0_-6px_20px_-10px_rgb(16_23_58/0.25)] backdrop-blur-lg md:hidden">
      {NAV.filter((i) => i.mobile).map((item) => {
        const active = isActive(item.href);
        return (
          <Link key={item.icon} href={href(item.href)} aria-current={active ? "page" : undefined}
            className={`flex h-[68px] flex-1 flex-col items-center justify-center gap-1 text-xs ${
              active ? "font-bold text-teal-ink" : "text-muted"}`}>
            <span className={`flex h-8 w-14 items-center justify-center rounded-full transition-colors ${active ? "bg-teal-tint" : ""}`}>
              <Icon name={item.icon} className={active ? "text-teal" : undefined} />
            </span>
            {item.label}
          </Link>
        );
      })}
    </nav>
  );
}

/** Placeholders the same size as the rail and the tab bar, shown until the trip id is known. */
export function NavRailShell() {
  return <div aria-hidden="true" className="hidden w-[88px] shrink-0 bg-ink md:block" />;
}

export function TabBarShell() {
  return (
    <div aria-hidden="true"
      className="fixed inset-x-0 bottom-0 z-20 h-[calc(68px+env(safe-area-inset-bottom))] border-t border-line bg-surface md:hidden" />
  );
}
