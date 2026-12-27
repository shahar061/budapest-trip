import type { ReactNode } from "react";
import type { HomeText } from "@/app/[locale]/welcome/content";
import type { Locale } from "@/i18n/locales";

/*
 * Pieces of the mobile app, drawn with an example trip. They only illustrate the text beside them,
 * so each one is hidden from screen readers.
 */

type Preview = HomeText["preview"];

const ICONS = {
  bath: <path d="M3 13h18v3a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4zM8 10c-1.5-1.5 1-2.5 0-5M13 10c-1.5-1.5 1-2.5 0-5M18 10c-1.5-1.5 1-2.5 0-5" />,
  sight: <path d="M3 9l9-5 9 5zM5 20h14M6 9v8M10 9v8M14 9v8M18 9v8" />,
  bar: <path d="M4 4h16l-8 9zM12 13v7M8 20h8" />,
  food: <path d="M7 3v18M4 3v5a3 3 0 0 0 6 0V3M17 21v-8c-2-1-3-3-3-5 0-3 1.5-5 3-5z" />,
  market: <path d="M4 9l1.5-5h13L20 9M4 9v11h16V9M4 9a2.7 2.7 0 0 0 5.3 0 2.7 2.7 0 0 0 5.4 0A2.7 2.7 0 0 0 20 9" />,
  check: <path d="M5 12.5l5 5L19 7" />,
  link: <path d="M10 14a4 4 0 0 0 6 0l3-3a4 4 0 0 0-6-6l-1 1M14 10a4 4 0 0 0-6 0l-3 3a4 4 0 0 0 6 6l1-1" />,
  ticket: <path d="M6 3h8l4 4v14H6zM9 12h6M9 16h6" />,
  train: <><rect x="5" y="3" width="14" height="14" rx="3" /><path d="M5 11h14M8 21l2-4M16 21l-2-4M9 14h.01M15 14h.01" /></>,
  mail: <><rect x="3" y="5" width="18" height="14" rx="3" /><path d="M4 7l8 6 8-6" /></>,
};

export function SiteIcon({ name, size = 22, strokeWidth = 2 }: { name: keyof typeof ICONS; size?: number; strokeWidth?: number }) {
  return (
    <svg aria-hidden="true" width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor"
      strokeWidth={strokeWidth} strokeLinecap="round" strokeLinejoin="round" className="shrink-0">
      {ICONS[name]}
    </svg>
  );
}

const TILES = {
  bath: "bg-site-violet text-white",
  sight: "bg-site-violet text-white",
  bar: "bg-site-ink text-site-sun",
  food: "bg-site-coral text-white",
  market: "bg-site-sun text-site-ink",
  ticket: "bg-site-sun-tint text-site-sun-ink",
  train: "bg-site-sun-tint text-site-sun-ink",
};

function Row({ icon, title, note, end }: { icon: keyof typeof TILES; title: string; note: string; end?: ReactNode }) {
  return (
    <div className="flex items-center gap-[11px] rounded-[18px] bg-white px-3 py-[11px] text-site-ink">
      <span className={`flex size-10 shrink-0 items-center justify-center rounded-xl ${TILES[icon]}`}><SiteIcon name={icon} /></span>
      <div className="min-w-0 flex-1">
        <div className="text-[15px] font-bold">{title}</div>
        <div className="mt-0.5 text-[13px] text-site-muted">{note}</div>
      </div>
      {end}
    </div>
  );
}

/** The trip-day screen in a phone. */
export function PhonePreview({ text }: { text: Preview }) {
  return (
    <div aria-hidden="true" className="w-[312px] max-w-full overflow-hidden rounded-[44px] border-[9px] border-site-ink bg-site-ground text-site-ink">
      <div className="bg-linear-to-b from-site-ink to-[#4a1fa0] px-4 pt-[30px] pb-10 text-[25px] leading-tight font-extrabold text-white">{text.day}</div>
      <div className="relative mx-3.5 -mt-[26px] flex gap-1.5">
        {text.weekdays.map((d, i) => (
          <span key={d} className={`flex-1 rounded-[13px] py-[7px] text-center text-[11px] ${i === 1 ? "bg-site-coral" : "bg-white"}`}>
            {d}<b className="block text-base font-extrabold">{13 + i}</b>
          </span>
        ))}
      </div>
      <div className="flex flex-col gap-[9px] px-3.5 pt-3.5 pb-[22px]">
        <div className="rounded-[22px] bg-site-violet p-[15px] text-white">
          <div className="flex items-center justify-between text-[13px] font-semibold">
            <span>{text.next}</span>
            <span className="rounded-full bg-site-sun px-2.5 py-1 font-bold text-site-ink">{text.nextIn}</span>
          </div>
          <div className="mt-[9px] text-xl font-extrabold">{text.bath}</div>
          <div className="mt-[3px] text-[13px]">{text.nextTime}</div>
        </div>
        <Row icon="sight" title={text.sight} note="09:30" end={<span className="text-site-mint-ink"><SiteIcon name="check" size={20} strokeWidth={3} /></span>} />
        <Row icon="bar" title={text.bar} note="20:00" />
      </div>
    </div>
  );
}

/** What an import finds, with the places ticked. */
export function ImportPreview({ text }: { text: Preview }) {
  return (
    <div aria-hidden="true" className="flex flex-col gap-[9px]">
      <div className="flex items-center gap-2.5 rounded-[18px] bg-white px-[15px] py-[13px] text-[15px] text-site-muted">
        <SiteIcon name="link" size={20} />{text.link}
      </div>
      <div className="px-1 pt-1.5 text-[15px] font-extrabold text-site-ink">{text.found}</div>
      {([["bath", text.bath, text.baths], ["bar", text.bar, text.bars], ["market", text.market, text.markets]] as const).map(([icon, title, note]) => (
        <Row key={icon} icon={icon} title={title} note={note}
          end={<span className="flex size-[26px] items-center justify-center rounded-[9px] bg-site-coral text-site-ink"><SiteIcon name="check" size={17} strokeWidth={3} /></span>} />
      ))}
    </div>
  );
}

/** One day's stops with the way between them. */
export function DayPreview({ text }: { text: Preview }) {
  const leg = (way: string) => (
    <div className="flex items-center gap-2 px-5 py-0.5 text-sm text-site-muted"><SiteIcon name="train" size={17} />{way}</div>
  );
  return (
    <div aria-hidden="true" className="flex flex-col gap-[7px] rounded-[32px] bg-site-violet-tint p-[22px]">
      <Row icon="sight" title={text.sight} note="09:30" />
      {leg(text.leg1)}
      <Row icon="bath" title={text.bath} note="13:30" />
      {leg(text.leg2)}
      <Row icon="bar" title={text.bar} note="20:00" />
    </div>
  );
}

/** Shared expenses and who paid. */
export function ExpensesPreview({ text, locale }: { text: Preview; locale: Locale }) {
  const [a, b] = text.payers;
  const payer = (name: string) => (
    <span className={`flex size-7 items-center justify-center rounded-full text-[13px] font-bold ${name === a ? "bg-site-coral-tint text-site-coral-ink" : "bg-site-violet-tint text-site-deep"}`}>{name}</span>
  );
  return (
    <div aria-hidden="true" className="flex flex-col gap-[9px] rounded-[32px] bg-site-coral-tint p-[22px]">
      <Row icon="food" title={text.coffee} note={`€ ${(4.5).toLocaleString(locale, { minimumFractionDigits: 2 })}`} end={payer(a)} />
      <Row icon="bath" title={text.tickets} note={`${(8800).toLocaleString(locale)} Ft`} end={payer(b)} />
      <Row icon="bar" title={text.dinner} note={`${(12500).toLocaleString(locale)} Ft`} end={payer(a)} />
    </div>
  );
}

/** Tickets saved on the phone. */
export function TicketsPreview({ text }: { text: Preview }) {
  return (
    <div aria-hidden="true" className="flex flex-col gap-[9px]">
      <Row icon="ticket" title={text.tickets} note={text.saved} />
      <Row icon="train" title={text.train} note={text.saved} />
    </div>
  );
}
