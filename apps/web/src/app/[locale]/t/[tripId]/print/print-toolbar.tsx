"use client";

import Link from "next/link";
import { useTripHref } from "@/lib/use-trip-path";

/** Screen-only bar above the printable page. */
export function PrintToolbar() {
  const href = useTripHref();
  return (
    <div className="no-print flex flex-col gap-2 rounded-2xl border border-line bg-surface shadow-card p-3">
      <div className="flex items-center gap-2">
        <Link href={href("/timeline")} className="link-action h-10 px-2 text-sm leading-10">→ חזרה</Link>
        <button type="button" onClick={() => window.print()}
          className="btn btn-primary ms-auto h-10 px-4 text-sm">
          הדפסה / שמירה כ־PDF
        </button>
      </div>
      <p className="text-xs text-muted">
        במחשב: בחלון ההדפסה בוחרים ״שמירה כ־PDF״. באייפון: בחלון ההדפסה לוחצים על כפתור השיתוף ← ״שמירה בקבצים״.
      </p>
    </div>
  );
}
