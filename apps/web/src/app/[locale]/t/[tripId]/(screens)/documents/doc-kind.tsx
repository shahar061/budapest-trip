import { useTranslations } from "next-intl";
import type { DocumentKind } from "@trip/core";

/** Icon paths and tile colors per document kind, from the DocsWallet mockup. */
const KIND_STYLE: Record<DocumentKind, { path: string; tile: string }> = {
  flight: {
    path: "M10 3h2l5 8h4a1.5 1.5 0 0 1 0 3h-4l-5 8h-2l2.5-8H7l-2 2.5H3L4.2 12.5 3 8.5h2L7 11h5.5z",
    tile: "bg-[#E6EAF7] text-[#2B3C8A]",
  },
  lodging: {
    path: "M3 18V7M3 14h18v4M21 14v-2a3 3 0 0 0-3-3h-7v5M7 12.5a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3z",
    tile: "bg-[#E6EAF7] text-[#2B3C8A]",
  },
  ticket: { path: "M4 7h16v3a2 2 0 0 0 0 4v3H4v-3a2 2 0 0 0 0-4zM14 7v10", tile: "bg-accent-tint text-accent-ink" },
  insurance: { path: "M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z", tile: "bg-[#FBE9E1] text-[#8F3414]" },
  passport: { path: "M5 11h14v10H5zM8 11V8a4 4 0 0 1 8 0v3", tile: "bg-surface text-sun-ink" },
  other: { path: "M7 3h7l5 5v13H7zM14 3v5h5", tile: "bg-ground text-muted" },
};

export function DocKindIcon({ kind, size, className }: { kind: DocumentKind; size: number; className?: string }) {
  return (
    <svg aria-hidden="true" width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8"
      strokeLinecap="round" strokeLinejoin="round" className={className}><path d={KIND_STYLE[kind].path} /></svg>
  );
}

export function KindTile({ kind, size = 40 }: { kind: DocumentKind; size?: number }) {
  const { tile } = KIND_STYLE[kind];
  return (
    <span aria-hidden="true" style={{ width: size, height: size }}
      className={`flex flex-none items-center justify-center rounded-[10px] ${tile}`}>
      <DocKindIcon kind={kind} size={size / 2} />
    </span>
  );
}

export function OfflineCheck({ label, className = "" }: { label?: string; className?: string }) {
  const t = useTranslations("documents");
  return (
    <svg role="img" aria-label={label ?? t("offline")} width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
      strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={`flex-none ${className}`}>
      <circle cx="12" cy="12" r="9" /><path d="M8 12.5l3 3 5-6" />
    </svg>
  );
}

export function formatBytes(n: number | null): string | null {
  if (!n) return null;
  if (n < 1024 * 1024) return `${Math.max(1, Math.round(n / 1024))}KB`;
  return `${(n / 1024 / 1024).toFixed(1)}MB`;
}
