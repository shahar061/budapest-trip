"use client";

import { useEffect, useId, useRef, useState } from "react";
import { useIsDesktop } from "@/lib/use-is-desktop";

export type PickOption = {
  value: string;
  label: string;
  /** Shown before the label, e.g. a day's number in its color. */
  lead?: React.ReactNode;
  /** Quiet text at the end of the row. */
  hint?: string;
  /** Heading above the first option of a group. */
  group?: string;
};

const ROW = 44;
const GAP = 6;

/**
 * A button that opens the app's own menu instead of the computer's. The menu is a native popover, so
 * nothing can cut it off (it also works inside dialogs), and Escape or a click elsewhere closes it.
 */
export function PickMenu({ id, options, value, onPick, label, describedBy, width = 220, className, children }: {
  id?: string;
  options: PickOption[];
  /** The current choice, marked in the list. */
  value?: string;
  onPick: (value: string) => void;
  /** Accessible name; leave out when a <label> points at `id`. */
  label?: string;
  describedBy?: string;
  width?: number;
  className?: string;
  children: React.ReactNode;
}) {
  const menuId = useId();
  const trigger = useRef<HTMLButtonElement>(null);
  const menu = useRef<HTMLDivElement>(null);
  const [open, setOpen] = useState(false);

  const rows = () => [...(menu.current?.querySelectorAll<HTMLButtonElement>("[role=menuitemradio]") ?? [])];

  /** Below the button, or above it when there is more room there; lined up with the button's end. */
  function place() {
    const at = trigger.current?.getBoundingClientRect();
    const box = menu.current;
    if (!at || !box) return;
    const wide = Math.max(width, at.width);
    const below = window.innerHeight - at.bottom - GAP - 8;
    const above = at.top - GAP - 8;
    const up = below < Math.min(options.length * ROW + 16, 260) && above > below;
    const rtl = getComputedStyle(box).direction === "rtl";
    const left = rtl ? at.left : at.right - wide;
    Object.assign(box.style, {
      width: `${wide}px`,
      left: `${Math.min(Math.max(8, left), window.innerWidth - wide - 8)}px`,
      top: up ? "auto" : `${at.bottom + GAP}px`,
      bottom: up ? `${window.innerHeight - at.top + GAP}px` : "auto",
      maxHeight: `${Math.min(up ? above : below, 420)}px`,
    });
  }

  // The menu doesn't follow its button, so scrolling anything but the menu closes it.
  useEffect(() => {
    if (!open) return;
    const close = (e: Event) => {
      if (!(e.target instanceof Node && menu.current?.contains(e.target))) menu.current?.hidePopover();
    };
    window.addEventListener("scroll", close, true);
    window.addEventListener("resize", close);
    return () => {
      window.removeEventListener("scroll", close, true);
      window.removeEventListener("resize", close);
    };
  }, [open]);

  function onKeyDown(e: React.KeyboardEvent) {
    const all = rows();
    const now = all.indexOf(document.activeElement as HTMLButtonElement);
    const to = { ArrowDown: now + 1, ArrowUp: now - 1, Home: 0, End: all.length - 1 }[e.key];
    if (to === undefined) return;
    e.preventDefault();
    all[(to + all.length) % all.length]?.focus();
  }

  return (
    <>
      <button ref={trigger} id={id} type="button" popoverTarget={menuId} aria-haspopup="menu" aria-expanded={open}
        aria-label={label} aria-describedby={describedBy} className={className}>
        {children}
      </button>
      <div ref={menu} id={menuId} popover="auto" role="menu" aria-label={label} onKeyDown={onKeyDown}
        onBeforeToggle={(e) => e.newState === "open" && place()}
        onToggle={(e) => {
          setOpen(e.newState === "open");
          if (e.newState !== "open" || !menu.current) return;
          const row = rows().find((r) => r.ariaChecked === "true") ?? rows()[0];
          row?.focus({ preventScroll: true });
          if (row) menu.current.scrollTop = row.offsetTop - menu.current.clientHeight / 2;
        }}
        className="fixed inset-auto m-0 overflow-y-auto rounded-[20px] border border-line bg-surface p-1.5 text-start font-sans text-[15px] font-normal text-ink shadow-float">
        {options.map((o, i) => (
          <div key={o.value} role="none">
            {o.group && o.group !== options[i - 1]?.group && (
              <p role="presentation" className="px-3 pt-2 pb-1 text-[13px] text-muted">{o.group}</p>
            )}
            <button type="button" role="menuitemradio" aria-checked={o.value === value} tabIndex={-1}
              onClick={() => {
                menu.current?.hidePopover();
                onPick(o.value);
              }}
              className={`flex min-h-11 w-full items-center gap-3 rounded-[14px] px-3 py-1.5 text-start transition-colors hover:bg-accent-tint focus-visible:bg-accent-tint focus-visible:outline-none ${
                o.value === value ? "font-bold" : "font-medium"}`}>
              {o.lead}
              <span className="min-w-0 flex-1 break-words"><bdi>{o.label}</bdi></span>
              {o.hint && <span className="shrink-0 text-[13px] font-normal text-muted">{o.hint}</span>}
              {o.value === value && (
                <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2"
                  strokeLinecap="round" strokeLinejoin="round" className="shrink-0 text-accent"><path d="M5 12.5l5 5L19 7" /></svg>
              )}
            </button>
          </div>
        ))}
      </div>
    </>
  );
}

export function Chevron({ className = "" }: { className?: string }) {
  return (
    <svg aria-hidden="true" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"
      strokeLinecap="round" strokeLinejoin="round" className={`shrink-0 ${className}`}><path d="M6 9l6 6 6-6" /></svg>
  );
}

/**
 * A form field with a list to choose from: the app's own menu on a computer, the phone's picker on a
 * phone. Takes `value` with `onChange`, or `defaultValue` with `name` inside a form.
 */
export function Select({ id, name, value, defaultValue = "", onChange, options, label, className = "" }: {
  id?: string;
  name?: string;
  value?: string;
  defaultValue?: string;
  onChange?: (value: string) => void;
  options: PickOption[];
  /** Accessible name; leave out when a <label> points at `id`. */
  label?: string;
  className?: string;
}) {
  const desktop = useIsDesktop();
  const textId = useId();
  const input = useRef<HTMLInputElement>(null);
  const [own, setOwn] = useState(defaultValue);
  const current = value ?? own;

  // A form's reset() doesn't reach React state.
  useEffect(() => {
    const form = input.current?.form;
    const reset = () => setOwn(defaultValue);
    form?.addEventListener("reset", reset);
    return () => form?.removeEventListener("reset", reset);
  }, [defaultValue, desktop]);

  function pick(next: string) {
    setOwn(next);
    onChange?.(next);
  }

  if (!desktop) {
    const groups = [...new Set(options.map((o) => o.group))];
    const list = (group?: string) =>
      options.filter((o) => o.group === group).map((o) => <option key={o.value} value={o.value}>{o.label}</option>);
    return (
      <select id={id} name={name} aria-label={label} value={current} onChange={(e) => pick(e.target.value)} className={className}>
        {groups.map((g) => (g ? <optgroup key={g} label={g}>{list(g)}</optgroup> : list()))}
      </select>
    );
  }
  return (
    <>
      <PickMenu id={id} options={options} value={current} onPick={pick} label={label} describedBy={textId}
        className={`flex items-center justify-between gap-2 text-start ${className}`}>
        <span id={textId} className="min-w-0 truncate"><bdi>{options.find((o) => o.value === current)?.label}</bdi></span>
        <Chevron className="text-muted" />
      </PickMenu>
      {name && <input ref={input} type="hidden" name={name} value={current} />}
    </>
  );
}
