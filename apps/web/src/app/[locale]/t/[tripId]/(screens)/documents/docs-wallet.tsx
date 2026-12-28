"use client";

import { useTranslations } from "next-intl";
import { useFormat } from "@/lib/trip-format";
import { useEffect, useMemo, useRef, useState } from "react";
import { DOCUMENT_KINDS, type DocumentKind, type TripDocument } from "@trip/core";
import { useDocuments } from "@/lib/documents/store";
import { useTripData } from "@/lib/trip-data";
import { tripToday } from "@/lib/days";
import { useOnline } from "@/lib/offline/use-online";
import { KindTile, OfflineCheck, formatBytes } from "./doc-kind";
import { UploadDialog } from "./upload-dialog";

const KIND_ORDER = Object.keys(DOCUMENT_KINDS) as DocumentKind[];
const byDate = (a: TripDocument, b: TripDocument) =>
  (a.relevant_on ?? "9999").localeCompare(b.relevant_on ?? "9999") || a.created_at.localeCompare(b.created_at);

/**
 * The next relevant document up top, then everything grouped by kind: the documents tab on a phone,
 * and the panel beside the hotels (`inPanel`) on a computer.
 */
export function DocsWallet({ inPanel = false }: { inPanel?: boolean }) {
  const t = useTranslations("documents");
  const tl = useTranslations("labels");
  const { docs } = useDocuments();
  const { destination } = useTripData();
  const [uploading, setUploading] = useState(false);
  const [openId, setOpenId] = useState<string | null>(null);
  const online = useOnline();
  const open = docs.find((d) => d.id === openId) ?? null;

  const next = useMemo(() => {
    const today = tripToday(destination.timezone);
    return docs.filter((d) => !d.is_sensitive && d.relevant_on && d.relevant_on >= today).sort(byDate)[0] ?? null;
  }, [docs, destination.timezone]);

  const groups = useMemo(
    () =>
      KIND_ORDER.map((kind) => ({
        kind,
        docs: docs.filter((d) => d.kind === kind && d.id !== next?.id).sort(byDate),
      })).filter((g) => g.docs.length > 0),
    [docs, next],
  );

  const Title = inPanel ? "h2" : "h1";
  const Heading = inPanel ? "h3" : "h2";

  return (
    <>
      <header className={`flex flex-none items-center justify-between ${inPanel ? "px-5 pt-4" : "h-14 border-b border-line bg-surface px-4"}`}>
        <Title className={`font-display font-bold ${inPanel ? "text-xl" : "text-lg"}`}>{t("title")}</Title>
        <button type="button" aria-label={t("upload")} onClick={() => setUploading(true)} disabled={!online}
          title={online ? undefined : t("uploadOnline")}
          className="btn btn-soft size-11">
          <svg aria-hidden="true" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor"
            strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M12 16V5M7 9l5-5 5 5M5 20h14" /></svg>
        </button>
      </header>

      <div className={`mx-auto flex w-full max-w-2xl flex-col gap-2.5 ${inPanel ? "px-5 pt-2 pb-5" : "px-4 py-3"}`}>
        {docs.length === 0 ? (
          <section className={`flex flex-col items-center gap-3 text-center ${inPanel ? "py-6" : "py-16"}`}>
            <KindTile kind="other" size={56} />
            <p className="max-w-xs text-muted">{t("intro")}</p>
            <button type="button" onClick={() => setUploading(true)} disabled={!online}
              className="btn btn-primary h-12 px-5">{t("uploadFirst")}</button>
          </section>
        ) : (
          <>
            {next && (
              <>
                <Heading className="text-xs font-bold text-muted">{t("upNext")}</Heading>
                <NextUp doc={next} onDetails={() => setOpenId(next.id)} />
              </>
            )}
            {groups.map((g) => (
              <section key={g.kind} aria-label={tl(`docKind.${g.kind}`)} className="flex flex-col gap-2.5">
                <Heading className="mt-2 text-xs font-bold text-muted">{tl(`docKind.${g.kind}`)}</Heading>
                {g.docs.map((d) => <DocRow key={d.id} doc={d} onOpen={() => setOpenId(d.id)} />)}
              </section>
            ))}
          </>
        )}
      </div>

      <UploadDialog open={uploading} onClose={() => setUploading(false)} />
      <DocSheet doc={open} onClose={() => setOpenId(null)} />
    </>
  );
}

function useSubtitle(doc: TripDocument): string {
  const f = useFormat();
  const { items, placeById } = useTripData();
  const item = doc.itinerary_item_id ? items.find((i) => i.id === doc.itinerary_item_id) : null;
  const itemName = item ? item.title ?? (item.place_id ? placeById.get(item.place_id)?.name : null) : null;
  return [doc.relevant_on && f.shortDay(doc.relevant_on), itemName, formatBytes(doc.size_bytes)].filter(Boolean).join(" · ");
}

function NextUp({ doc, onDetails }: { doc: TripDocument; onDetails: () => void }) {
  const t = useTranslations("documents");
  const tl = useTranslations("labels");
  const f = useFormat();
  const { hrefOf, cached } = useDocuments();
  const href = hrefOf(doc);
  const sub = useSubtitle(doc);
  return (
    <section aria-label={doc.title} className="flex flex-col gap-3 rounded-2xl bg-ink p-4 text-white">
      <div className="flex items-center justify-between gap-2">
        <span className="text-[13px] font-medium text-[#C9D2E0]">{tl(`docKindOne.${doc.kind}`)} · {doc.relevant_on && f.shortDay(doc.relevant_on)}</span>
        {cached.has(doc.id) && (
          <span className="inline-flex items-center gap-1 rounded-full bg-accent-tint px-2 py-0.5 text-xs font-medium text-accent-ink">
            <OfflineCheck label="" className="size-3.5" />{t("offline")}
          </span>
        )}
      </div>
      <button type="button" onClick={onDetails} className="text-start">
        <span className="block font-display text-2xl font-bold leading-tight">{doc.title}</span>
        {sub && <span className="mt-1 block text-xs text-[#C9D2E0]">{sub}</span>}
      </button>
      <OpenLink doc={doc} href={href} className="btn btn-primary h-12">
        {doc.kind === "flight" ? t("openBoardingPass") : t("openDocument")}
      </OpenLink>
    </section>
  );
}

function DocRow({ doc, onOpen }: { doc: TripDocument; onOpen: () => void }) {
  const t = useTranslations("documents");
  const { cached, caching } = useDocuments();
  const sub = useSubtitle(doc);
  const sensitive = doc.is_sensitive;
  return (
    <button type="button" onClick={onOpen}
      className={`flex min-h-16 w-full items-center gap-3 rounded-xl p-3 text-start ${
        sensitive ? "bg-sun-tint text-sun-ink" : "border border-line bg-surface"}`}>
      <KindTile kind={sensitive ? "passport" : doc.kind} />
      <span className="min-w-0 flex-1">
        <span className="block truncate font-bold">{doc.title}{sensitive && ` · ${t("protected")}`}</span>
        <span className={`block truncate text-xs ${sensitive ? "" : "text-muted"}`}>
          {sub || (sensitive ? t("opensAfterConfirm") : " ")}
        </span>
      </span>
      {caching.has(doc.id) ? (
        <span role="img" aria-label={t("savingOffline")} className="size-4 flex-none animate-spin rounded-full border-2 border-accent-ink border-t-transparent" />
      ) : cached.has(doc.id) ? (
        <OfflineCheck className="text-accent-ink" />
      ) : (
        <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"
          strokeLinecap="round" strokeLinejoin="round" className="flex-none text-muted ltr:-scale-x-100"><path d="M14 6l-6 6 6 6" /></svg>
      )}
    </button>
  );
}

function OpenLink({ doc, href, className, children }: { doc: TripDocument; href: string | null; className: string; children: React.ReactNode }) {
  const t = useTranslations("documents");
  if (!href) {
    return (
      <span className={`flex items-center justify-center rounded-xl px-4 text-sm font-bold opacity-50 ${className}`}>
        {t("notSaved")}
      </span>
    );
  }
  return (
    <a href={href} target="_blank" rel="noopener" aria-label={t("openNamed", { title: doc.title })}
      className={`flex items-center justify-center rounded-xl px-4 font-bold ${className}`}>
      {children}
    </a>
  );
}

/** Bottom sheet with a preview and the actions for one document. */
function DocSheet({ doc, onClose }: { doc: TripDocument | null; onClose: () => void }) {
  const tl = useTranslations("labels");
  const f = useFormat();
  const t = useTranslations("documents");
  const tc = useTranslations("common");
  const ref = useRef<HTMLDialogElement>(null);
  const { hrefOf, cached, caching, setOffline, remove } = useDocuments();
  const online = useOnline();
  const [revealed, setRevealed] = useState(false);
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [shownId, setShownId] = useState<string | null>(null);

  // Reset the per-document confirmations when a different document is shown.
  if ((doc?.id ?? null) !== shownId) {
    setShownId(doc?.id ?? null);
    setRevealed(false);
    setConfirmDelete(false);
  }

  useEffect(() => {
    const d = ref.current;
    if (!d) return;
    if (doc && !d.open) d.showModal();
    if (!doc && d.open) d.close();
  }, [doc]);

  const href = doc ? hrefOf(doc) : null;
  const hidden = !!doc?.is_sensitive && !revealed;
  const isImage = !!doc?.mime_type?.startsWith("image/");

  return (
    <dialog ref={ref} onClose={onClose} aria-label={doc?.title ?? t("document")}
      className="m-0 mt-auto w-full max-w-none rounded-t-2xl bg-surface p-0 text-ink backdrop:bg-ink/40 md:m-auto md:max-w-md md:rounded-2xl">
      {doc && (
        <div className="flex flex-col gap-4 p-4 pb-[calc(16px+env(safe-area-inset-bottom))]">
          <div className="flex items-center gap-3">
            <KindTile kind={doc.kind} />
            <div className="min-w-0 flex-1">
              <h2 className="truncate font-display text-lg font-bold">{doc.title}</h2>
              <p className="text-xs text-muted">{tl(`docKindOne.${doc.kind}`)}{doc.relevant_on && ` · ${f.shortDay(doc.relevant_on)}`}</p>
            </div>
            <button type="button" onClick={onClose} aria-label={tc("close")} className="btn btn-ghost size-11">
              <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"><path d="M6 6l12 12M18 6L6 18" /></svg>
            </button>
          </div>

          {hidden ? (
            <button type="button" onClick={() => setRevealed(true)}
              className="flex h-12 items-center justify-center gap-2 rounded-xl bg-sun-tint font-bold text-sun-ink">
              {t("showSensitive")}
            </button>
          ) : (
            <>
              {isImage && href && (
                // eslint-disable-next-line @next/next/no-img-element -- signed or offline URL, not optimizable
                <img src={href} alt={doc.title} className="max-h-[50dvh] w-full rounded-xl border border-line object-contain" />
              )}
              <OpenLink doc={doc} href={href} className="btn btn-primary h-12">{t("open")}</OpenLink>
            </>
          )}

          <label className="flex min-h-12 items-center justify-between gap-3 rounded-xl border border-line px-3">
            <span>
              <span className="block font-medium">{t("offline")}</span>
              <span className="block text-xs text-muted">
                {caching.has(doc.id) ? t("savingHere") : cached.has(doc.id) ? t("savedHere") : t("willSave")}
              </span>
            </span>
            <input type="checkbox" role="switch" checked={doc.available_offline} disabled={!online}
              onChange={(e) => setOffline(doc, e.target.checked)} className="size-5 accent-accent" />
          </label>

          {confirmDelete ? (
            <div className="flex gap-2">
              <button type="button" onClick={async () => { onClose(); await remove(doc); }}
                className="btn btn-danger h-12 flex-1">{t("deleteForever")}</button>
              <button type="button" onClick={() => setConfirmDelete(false)}
                className="btn btn-soft h-12 flex-1">{tc("cancel")}</button>
            </div>
          ) : (
            <button type="button" onClick={() => setConfirmDelete(true)} disabled={!online}
              className="btn btn-ghost h-11 text-sm text-[#B4441C]">{t("delete")}</button>
          )}
        </div>
      )}
    </dialog>
  );
}
