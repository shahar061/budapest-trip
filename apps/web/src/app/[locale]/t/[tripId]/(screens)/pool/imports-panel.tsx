"use client";

import { useTranslations } from "next-intl";
import { useEffect, useState } from "react";
import { ImportForm, KindIcon, StatusChip, useImportTexts } from "@/components/video-parts";
import { useTripData } from "@/lib/trip-data";
import type { ImportAllowance } from "@/lib/videos/allowance";
import { useVideos } from "@/lib/videos/store";
import { ImportDetail, useNewTitle } from "../videos/import-detail";

/** Computers: finding places in a link, a video or pasted text, beside the pool they are added to. */
export function ImportsPanel() {
  const t = useTranslations("imports");
  const { showPlaces } = useTripData();
  const { imports, candidatesOf } = useVideos();
  const { kindLabel } = useImportTexts();
  const newTitle = useNewTitle();
  const left = useImportsLeft();
  // The newest import starts open while it still has something to do.
  const [openId, setOpenId] = useState<string | null>(() => {
    const newest = imports[0];
    return newest && (newest.status !== "ready" || candidatesOf(newest.id).some((c) => c.status !== "accepted")) ? newest.id : null;
  });

  return (
    <div className="flex flex-col gap-4 bg-sun p-5 lg:p-6">
      <div>
        <h2 className="font-title text-[26px] leading-tight font-bold">{t("panelTitle")}</h2>
        {left !== null && <p className="text-sm text-[#4A3300]">{t("left", { n: left })}</p>}
      </div>
      <div className="rounded-2xl bg-surface p-4"><ImportForm onStarted={setOpenId} compact /></div>
      {imports.length > 0 && (
        <ul aria-label={t("listLabel")} className="flex flex-col gap-2">
          {imports.map((v) => {
            const open = v.id === openId;
            return (
              <li key={v.id} className="rounded-2xl bg-surface">
                <h3>
                  <button type="button" onClick={() => setOpenId(open ? null : v.id)} aria-expanded={open} aria-controls={`import-${v.id}`}
                    className="flex w-full items-center gap-3 rounded-2xl p-4 text-start">
                    <span className="flex min-w-0 flex-1 flex-col items-start gap-1">
                      <span className="inline-flex items-center gap-1 text-xs text-muted"><KindIcon video={v} />{kindLabel(v)}</span>
                      <span className="line-clamp-2 text-[15px] leading-snug font-bold break-words" dir="auto">
                        {v.title ?? (v.status === "failed" ? t("noTitle") : newTitle(v))}
                      </span>
                      <StatusChip video={v} count={candidatesOf(v.id).length} />
                    </span>
                    <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"
                      strokeLinecap="round" strokeLinejoin="round" className={`shrink-0 text-muted transition-transform ${open ? "rotate-180" : ""}`}>
                      <path d="M6 9l6 6 6-6" />
                    </svg>
                  </button>
                </h3>
                {open && (
                  <div id={`import-${v.id}`} className="flex flex-col gap-3 px-4 pb-4">
                    <ImportDetail video={v} inPanel onAdded={showPlaces} />
                  </div>
                )}
              </li>
            );
          })}
        </ul>
      )}
    </div>
  );
}

/** Free imports left for this person on this trip; null when there is no limit or it isn't known. */
function useImportsLeft(): number | null {
  const { tripId, imports } = useVideos();
  const [left, setLeft] = useState<number | null>(null);
  // Starting an import takes one, a failed one gives it back.
  const spent = imports.map((v) => `${v.id}:${v.status === "failed"}`).join();
  useEffect(() => {
    let current = true;
    fetch(`/api/trips/${tripId}/videos`)
      .then((r) => (r.ok ? (r.json() as Promise<{ allowance: ImportAllowance | null }>) : null))
      .then((r) => {
        if (!current || !r) return;
        const a = r.allowance;
        setLeft(!a || a.unlimited ? null : Math.max(0, Math.min(a.tripLimit - a.tripUsed, a.personLimit - a.personUsed)));
      })
      .catch((e: Error) => console.error("load import allowance failed", { tripId, error: e.message }));
    return () => {
      current = false;
    };
  }, [tripId, spent]);
  return left;
}
