"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useTranslations } from "next-intl";
import { TripSwitcher } from "@/components/trip-switcher";
import { useTripHref } from "@/lib/use-trip-path";

const ICONS: Record<string, string> = {
  schedule: "M3 5h18v16H3zM3 10h18M8 3v4M16 3v4",
  pool: "M12 3l2.6 5.6 6.1.7-4.5 4.2 1.2 6-5.4-3-5.4 3 1.2-6L3.3 9.3l6.1-.7z",
  map: "M12 21s7-6.1 7-11a7 7 0 0 0-14 0c0 4.9 7 11 7 11zM12 12.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z",
  expenses: "M3 6h18v13H3zM3 10h18M16 15h2",
  documents: "M7 3h7l5 5v13H7zM14 3v5h5",
};

const TABS = [
  { href: "", icon: "schedule" },
  { href: "/pool", icon: "pool" },
  { href: "/map", icon: "map" },
  { href: "/expenses", icon: "expenses" },
  { href: "/documents", icon: "documents" },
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

/** Desktop: the four things the website is for. A section with several pages shows them in a second row. */
const SECTIONS = [
  { label: "plan", pages: ["", "/map", "/timeline"], tabs: [] },
  { label: "pool", pages: ["/pool", "/videos"], tabs: [["/pool", "pool"], ["/videos", "videos"]] },
  { label: "bookings", pages: ["/stays", "/documents"], tabs: [["/stays", "stays"], ["/documents", "documents"]] },
  { label: "expenses", pages: ["/expenses"], tabs: [] },
] as const;

/** Desktop: the trip, the sections and printing, across the top. */
export function TopBar({ name, dates, people }: { name: string; dates: string; people: string[] }) {
  const isActive = useActive();
  const href = useTripHref();
  const t = useTranslations("nav");
  const current = SECTIONS.find((s) => s.pages.some(isActive));
  return (
    <div className="sticky top-0 z-30 hidden md:block">
      <header className="flex h-[68px] items-center gap-3 bg-[linear-gradient(90deg,#4a1fa0,var(--color-ink))] px-4 text-white lg:gap-5 lg:px-6">
        {/* eslint-disable-next-line @next/next/no-img-element -- a small static icon */}
        <img src="/icons/icon-192.png" alt="" className="size-9 shrink-0 rounded-[10px]" />
        <TripSwitcher variant="bar" name={name} dates={dates} />
        <nav aria-label={t("label")} className="flex gap-1">
          {SECTIONS.map((s) => (
            <Link key={s.label} href={href(s.pages[0])} aria-current={s === current ? "page" : undefined}
              className={`flex h-11 items-center rounded-2xl px-3 text-[15px] transition-colors lg:px-4 ${
                s === current ? "bg-white font-bold text-ink" : "font-medium text-white hover:bg-white/10"}`}>
              {t(s.label)}
            </Link>
          ))}
        </nav>
        {people.length > 1 && (
          <ul className="ms-auto hidden -space-x-2 lg:flex rtl:space-x-reverse">
            {people.slice(0, 5).map((p, i) => (
              <li key={i} title={p} className={`flex size-8 items-center justify-center rounded-full border-2 border-white text-[13px] font-bold ${
                ["bg-[#C2183E]", "bg-accent", "bg-[#0B7450]", "bg-[#1A5796]", "bg-[#8A4F00]"][i]}`}>
                <span aria-hidden="true">{Array.from(p)[0]?.toLocaleUpperCase()}</span><span className="sr-only">{p}</span>
              </li>
            ))}
          </ul>
        )}
        <Link href={href("/print")} prefetch={false}
          className={`flex h-11 shrink-0 items-center rounded-2xl bg-sun px-4 text-[15px] font-bold text-ink hover:brightness-105 ${people.length > 1 ? "ms-auto lg:ms-0" : "ms-auto"}`}>
          {t("print")}
        </Link>
      </header>
      {current && current.tabs.length > 0 && (
        <nav aria-label={t(current.label)} className="flex gap-1 border-b border-line bg-surface px-4 lg:px-6">
          {current.tabs.map(([to, label]) => (
            <Link key={to} href={href(to)} aria-current={isActive(to) ? "page" : undefined}
              className={`flex h-11 items-center border-b-[3px] px-3 text-sm ${
                isActive(to) ? "border-accent font-bold" : "border-transparent text-muted hover:text-ink"}`}>
              {t(label)}
            </Link>
          ))}
        </nav>
      )}
    </div>
  );
}

/** Phone: five tabs along the bottom. Timeline, imports and lodging are reached from inside the schedule and pool. */
export function TabBar() {
  const isActive = useActive();
  const href = useTripHref();
  const t = useTranslations("nav");
  return (
    <nav aria-label={t("label")}
      className="fixed inset-x-0 bottom-0 z-20 flex border-t border-line/70 bg-surface/90 px-1 pb-[env(safe-area-inset-bottom)] shadow-[0_-6px_20px_-10px_rgb(16_23_58/0.25)] backdrop-blur-lg md:hidden">
      {TABS.map((item) => {
        const active = isActive(item.href);
        return (
          <Link key={item.icon} href={href(item.href)} aria-current={active ? "page" : undefined}
            className={`flex h-[68px] flex-1 flex-col items-center justify-center gap-1 text-xs ${
              active ? "font-bold text-accent-ink" : "text-muted"}`}>
            <span className={`flex h-8 w-14 items-center justify-center rounded-full transition-colors ${active ? "bg-accent-tint" : ""}`}>
              <Icon name={item.icon} className={active ? "text-accent" : undefined} />
            </span>
            {t(item.icon)}
          </Link>
        );
      })}
    </nav>
  );
}

/** Placeholders the same size as the top bar and the tab bar, shown until the trip is known. */
export function TopBarShell() {
  return <div aria-hidden="true" className="hidden h-[68px] shrink-0 bg-ink md:block" />;
}

export function TabBarShell() {
  return (
    <div aria-hidden="true"
      className="fixed inset-x-0 bottom-0 z-20 h-[calc(68px+env(safe-area-inset-bottom))] border-t border-line bg-surface md:hidden" />
  );
}
