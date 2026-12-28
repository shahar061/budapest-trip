"use client";

import { useTranslations } from "next-intl";
import { useState } from "react";
import { useDocuments } from "@/lib/documents/store";
import { useOnline } from "@/lib/offline/use-online";
import { useFormat } from "@/lib/trip-format";
import { DocKindIcon } from "./doc-kind";
import { DocSheet, byDate } from "./docs-wallet";
import { UploadDialog } from "./upload-dialog";

/** Computers: the trip's documents in date order, beside the hotels. */
export function DocsPanel() {
  const t = useTranslations("documents");
  const f = useFormat();
  const { docs } = useDocuments();
  const online = useOnline();
  const [uploading, setUploading] = useState(false);
  const [openId, setOpenId] = useState<string | null>(null);
  return (
    <div className="flex flex-col bg-sun p-5 lg:p-6">
      <div className="flex items-center justify-between gap-3 pb-3">
        <h2 className="font-title text-[26px] leading-tight font-bold">{t("title")}</h2>
        <button type="button" onClick={() => setUploading(true)} disabled={!online} title={online ? undefined : t("uploadOnline")}
          className="btn h-11 rounded-full bg-ink px-4 text-[15px] text-white">{t("uploadButton")}</button>
      </div>
      {docs.length === 0 && <p className="border-t border-ink/15 pt-3 text-sun-ink">{t("intro")}</p>}
      <ul>
        {docs.slice().sort(byDate).map((d) => (
          <li key={d.id} className="border-t border-ink/15">
            <button type="button" onClick={() => setOpenId(d.id)}
              className="flex min-h-[60px] w-full items-center gap-3 rounded-xl py-2 text-start hover:underline hover:underline-offset-4">
              <DocKindIcon kind={d.is_sensitive ? "passport" : d.kind} size={21} className="shrink-0 text-[#A81235]" />
              <span className="min-w-0 flex-1 text-base leading-snug font-medium break-words"><bdi>{d.title}</bdi></span>
              <span className="shrink-0 text-[15px] text-sun-ink">{d.is_sensitive ? t("protected") : d.relevant_on && f.shortDay(d.relevant_on)}</span>
            </button>
          </li>
        ))}
      </ul>
      <UploadDialog open={uploading} onClose={() => setUploading(false)} />
      <DocSheet doc={docs.find((d) => d.id === openId) ?? null} onClose={() => setOpenId(null)} />
    </div>
  );
}
