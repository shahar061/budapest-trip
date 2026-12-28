"use client";

import { useTranslations } from "next-intl";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { isTextImport } from "@trip/core";
import { ImportForm, KindIcon, StatusChip, useImportTexts } from "@/components/video-parts";
import { useIsDesktop } from "@/lib/use-is-desktop";
import { useTripHref } from "@/lib/use-trip-path";
import { useVideos } from "@/lib/videos/store";
import { ImportDetail, useNewTitle } from "./import-detail";

type Filter = "all" | "videos" | "texts";

/** Every import on a phone. On a computer imports are part of the Places screen, so this address leads there. */
export function VideosScreen() {
  const desktop = useIsDesktop();
  const router = useRouter();
  const href = useTripHref();
  const places = href("/pool");
  useEffect(() => {
    if (desktop) router.replace(places);
  }, [desktop, router, places]);
  return desktop ? null : <ImportList />;
}

/** The imports (videos, articles, pasted text), and under them the selected one's summary and places. */
function ImportList() {
  const t = useTranslations("imports");
  const { imports, candidatesOf } = useVideos();
  const { kindLabel } = useImportTexts();
  const newTitle = useNewTitle();
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [filter, setFilter] = useState<Filter>("all");
  const texts = imports.filter((v) => isTextImport(v.platform));
  const counts: Record<Filter, number> = { all: imports.length, videos: imports.length - texts.length, texts: texts.length };
  const shown = filter === "all" ? imports : filter === "texts" ? texts : imports.filter((v) => !isTextImport(v.platform));
  const selected = imports.find((v) => v.id === selectedId) ?? shown[0] ?? null;
  const newPlaces = imports.reduce((n, v) => n + candidatesOf(v.id).filter((c) => c.status !== "accepted").length, 0);
  const FILTERS: [Filter, string][] = [["all", t("filter.all")], ["videos", t("filter.videos")], ["texts", t("filter.texts")]];

  function started(id: string) {
    setSelectedId(id);
    setFilter("all");
  }

  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <aside aria-label={t("listLabel")} className="flex flex-col gap-4 border-b border-line bg-surface p-4">
        <div>
          <h1 className="font-display text-xl font-bold">{t("title")}</h1>
          <p className="text-xs text-muted">
            {t("counts", { imports: imports.length, places: newPlaces })}
          </p>
        </div>
        <ImportForm onStarted={started} compact />
        {imports.length > 0 && (
          <div role="group" aria-label={t("filterKind")} className="flex gap-1 rounded-xl bg-ground p-1">
            {FILTERS.map(([key, label]) => (
              <button key={key} type="button" aria-pressed={filter === key} onClick={() => setFilter(key)}
                className={`h-9 flex-1 rounded-lg text-[13px] ${filter === key ? "bg-surface font-bold shadow-card" : "font-medium text-muted hover:text-ink"}`}>
                {label} · {counts[key]}
              </button>
            ))}
          </div>
        )}
        <ul className="flex flex-col gap-1.5">
          {imports.length === 0 && <li className="py-6 text-center text-sm text-muted">{t("empty")}</li>}
          {imports.length > 0 && shown.length === 0 && <li className="py-6 text-center text-sm text-muted">{t("emptyKind")}</li>}
          {shown.map((v) => {
            const active = v.id === selected?.id;
            return (
              <li key={v.id}>
                <button type="button" onClick={() => setSelectedId(v.id)} aria-current={active ? "true" : undefined}
                  className={`flex w-full flex-col items-start gap-1 rounded-xl border p-3 text-start ${active ? "border-accent bg-accent-tint/50" : "border-line bg-surface hover:bg-ground"}`}>
                  <span className="inline-flex items-center gap-1 text-[11px] font-medium text-muted"><KindIcon video={v} />{kindLabel(v)}</span>
                  <span className="line-clamp-2 text-sm font-bold">{v.title ?? (v.status === "failed" ? t("noTitle") : newTitle(v))}</span>
                  <StatusChip video={v} count={candidatesOf(v.id).length} />
                </button>
              </li>
            );
          })}
        </ul>
      </aside>

      <main className="flex min-w-0 flex-1 flex-col gap-4 p-4">
        {selected ? <ImportDetail key={selected.id} video={selected} /> : (
          <p className="py-16 text-center text-muted">{t("start")}</p>
        )}
      </main>
    </div>
  );
}
