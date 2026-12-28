"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { useTranslations } from "next-intl";
import { TripSwitcher } from "@/components/trip-switcher";
import type { CoverPhoto } from "@/lib/cover";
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

/** Desktop: the four things the website is for, and the addresses that belong to each. */
const SECTIONS = [
  { label: "plan", pages: ["", "/map", "/timeline"] },
  { label: "pool", pages: ["/pool", "/videos"] },
  { label: "bookings", pages: ["/stays", "/documents"] },
  { label: "expenses", pages: ["/expenses"] },
] as const;

/** Two older pages that keep their own name on a computer, though they belong to the plan. */
const OWN_NAME = ["map", "timeline"] as const;

const SUNSET = "linear-gradient(180deg,#4a1fa0 0%,#8b2f8f 45%,#e8506a 80%,#ffa84d 100%)";

/** Desktop: the trip's photo with the sections over it, tall on the plan and lower on the other pages. */
export function TopBar({ tripId, name, dates, people, photo }: {
  tripId: string; name: string; dates: string; people: string | null; photo: CoverPhoto | null;
}) {
  const isActive = useActive();
  const href = useTripHref();
  const t = useTranslations("nav");
  const cover = useCover(tripId, photo);
  const current = SECTIONS.find((s) => s.pages.some(isActive));
  const page = OWN_NAME.find((p) => isActive(`/${p}`)) ?? current?.label ?? "plan";
  const onPlan = page === "plan";
  return (
    <header className={`relative hidden shrink-0 flex-col justify-between text-white md:flex ${onPlan ? "h-[250px]" : "h-[180px]"}`}>
      <div aria-hidden="true" className="absolute inset-0 overflow-hidden" style={{ background: cover?.color ?? SUNSET }}>
        {cover && (
          // eslint-disable-next-line @next/next/no-img-element -- Unsplash asks for its own address, already sized
          <img src={wide(cover.url)} alt="" className="size-full object-cover" />
        )}
        {/* Keeps the links and the name readable on any photo. */}
        <div className="absolute inset-0 bg-[linear-gradient(180deg,rgb(27_16_54/0.82)_0,rgb(27_16_54/0.5)_76px,rgb(27_16_54/0.12)_120px,rgb(27_16_54/0.72)_100%)]" />
      </div>

      <div className="relative z-30 flex h-[76px] items-center gap-3 px-5 lg:gap-5 lg:px-7">
        {/* eslint-disable-next-line @next/next/no-img-element -- a small static icon */}
        <img src="/icons/icon-192.png" alt="" className="size-[38px] shrink-0 rounded-[10px]" />
        <nav aria-label={t("label")} className="flex gap-1">
          {SECTIONS.map((s) => (
            <Link key={s.label} href={href(s.pages[0])} aria-current={s === current ? "page" : undefined}
              className={`flex h-11 items-center rounded-full px-3 text-base transition-colors lg:px-3.5 ${
                s === current ? "bg-ink font-bold" : "font-medium hover:bg-white/15"}`}>
              {t(s.label)}
            </Link>
          ))}
        </nav>
        <div className="ms-auto"><TripSwitcher variant="bar" /></div>
        <Link href={href("/print")} prefetch={false}
          className="flex h-11 shrink-0 items-center rounded-full bg-white px-4 text-[15px] font-bold text-ink transition-colors hover:bg-lavender">
          {t("print")}
        </Link>
      </div>

      <div className="relative flex items-end justify-between gap-5 ps-5 pe-[300px] pb-4 lg:ps-7 lg:pe-[440px]">
        <div className="min-w-0 [text-shadow:0_2px_16px_rgb(27_16_54/0.6)]">
          <h1 className={`-mx-5 -my-3 truncate px-5 py-3 font-title leading-[1.15] font-extrabold ${onPlan ? "text-[64px] lg:text-[80px]" : "text-[48px]"}`}>
            {onPlan ? <bdi>{name}</bdi> : t(page)}
          </h1>
          <p className="truncate font-medium">{onPlan ? <>{dates}{people && <>, <span dir="auto">{people}</span></>}</> : <span dir="auto">{name}</span>}</p>
        </div>
        {cover && (
          <p className="hidden shrink-0 pb-0.5 text-xs text-white/85 xl:block">
            {t.rich("photoBy", {
              author: () => <a href={cover.authorUrl} target="_blank" rel="noreferrer" className="underline underline-offset-2" dir="auto">{cover.author}</a>,
              site: () => <a href={cover.link} target="_blank" rel="noreferrer" className="underline underline-offset-2">Unsplash</a>,
            })}
          </p>
        )}
      </div>
    </header>
  );
}

/** The kept photo is sized for a phone; ask Unsplash for one as wide as a computer's screen. */
function wide(url: string): string {
  const u = new URL(url);
  u.searchParams.set("w", "2000");
  u.searchParams.set("h", "700");
  return u.href;
}

/** The trip's photo. A trip that has none yet gets one the first time it is opened, as on the phone. */
function useCover(tripId: string, stored: CoverPhoto | null): CoverPhoto | null {
  const [found, setFound] = useState<{ tripId: string; cover: CoverPhoto | null } | null>(null);
  const missing = !stored;
  useEffect(() => {
    if (!missing || !window.matchMedia("(min-width: 768px)").matches) return;
    let live = true;
    fetch(`/api/trips/${tripId}/cover`, { method: "POST", headers: { "content-type": "application/json" }, body: "{}" })
      .then((r) => (r.ok ? (r.json() as Promise<{ cover: CoverPhoto | null }>) : null))
      .then((r) => live && r && setFound({ tripId, cover: r.cover }))
      .catch((e: Error) => console.error("load cover failed", { tripId, error: e.message }));
    return () => {
      live = false;
    };
  }, [tripId, missing]);
  return stored ?? (found?.tripId === tripId ? found.cover : null);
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
  return <div aria-hidden="true" className="hidden h-[180px] shrink-0 bg-ink md:block" />;
}

export function TabBarShell() {
  return (
    <div aria-hidden="true"
      className="fixed inset-x-0 bottom-0 z-20 h-[calc(68px+env(safe-area-inset-bottom))] border-t border-line bg-surface md:hidden" />
  );
}
