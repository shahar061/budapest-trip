"use client";

import { useEffect, useMemo, useRef, useState } from "react";
import { DOCUMENT_KINDS, type DocumentKind, type TripDocument } from "@trip/core";
import { useDocuments } from "@/lib/documents/store";
import { useTripData } from "@/lib/trip-data";
import { dayLabel, tripToday } from "@/lib/days";
import { useOnline } from "@/lib/offline/use-online";
import { KindTile, OfflineCheck, formatBytes } from "./doc-kind";
import { UploadDialog } from "./upload-dialog";

const KIND_ORDER = Object.keys(DOCUMENT_KINDS) as DocumentKind[];
const KIND_ONE: Record<DocumentKind, string> = {
  flight: "טיסה", lodging: "לינה", ticket: "כרטיס", insurance: "ביטוח", passport: "דרכון", other: "מסמך",
};

const dateText = (iso: string | null) => {
  if (!iso) return null;
  const d = dayLabel(iso);
  return `${d.weekday} ${d.full}`;
};

const byDate = (a: TripDocument, b: TripDocument) =>
  (a.relevant_on ?? "9999").localeCompare(b.relevant_on ?? "9999") || a.created_at.localeCompare(b.created_at);

/** The documents tab: the next relevant document up top, then everything grouped by kind. */
export function DocsWallet() {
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

  return (
    <>
      <header className="flex h-14 flex-none items-center justify-between border-b border-line bg-surface px-4 md:px-5">
        <h1 className="font-display text-lg font-bold">מסמכים</h1>
        <button type="button" aria-label="העלאת מסמך" onClick={() => setUploading(true)} disabled={!online}
          title={online ? undefined : "העלאה זמינה רק עם חיבור"}
          className="flex size-11 items-center justify-center rounded-xl border border-line bg-surface disabled:opacity-40">
          <svg aria-hidden="true" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor"
            strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round"><path d="M12 16V5M7 9l5-5 5 5M5 20h14" /></svg>
        </button>
      </header>

      <main className="mx-auto flex w-full max-w-2xl flex-col gap-2.5 px-4 py-3">
        {docs.length === 0 ? (
          <section className="flex flex-col items-center gap-3 py-16 text-center">
            <KindTile kind="other" size={56} />
            <p className="max-w-xs text-muted">כרטיסי טיסה, אישורי הזמנה, ביטוח ודרכונים במקום אחד. אפשר לסמן כל מסמך לשימוש בלי קליטה.</p>
            <button type="button" onClick={() => setUploading(true)} disabled={!online}
              className="h-12 rounded-xl bg-teal px-5 font-bold text-white disabled:opacity-40">העלאת מסמך ראשון</button>
          </section>
        ) : (
          <>
            {next && (
              <>
                <h2 className="text-xs font-bold text-muted">הבא בתור</h2>
                <NextUp doc={next} onDetails={() => setOpenId(next.id)} />
              </>
            )}
            {groups.map((g) => (
              <section key={g.kind} aria-label={DOCUMENT_KINDS[g.kind]} className="flex flex-col gap-2.5">
                <h2 className="mt-2 text-xs font-bold text-muted">{DOCUMENT_KINDS[g.kind]}</h2>
                {g.docs.map((d) => <DocRow key={d.id} doc={d} onOpen={() => setOpenId(d.id)} />)}
              </section>
            ))}
          </>
        )}
      </main>

      <UploadDialog open={uploading} onClose={() => setUploading(false)} />
      <DocSheet doc={open} onClose={() => setOpenId(null)} />
    </>
  );
}

function useSubtitle(doc: TripDocument): string {
  const { items, placeById } = useTripData();
  const item = doc.itinerary_item_id ? items.find((i) => i.id === doc.itinerary_item_id) : null;
  const itemName = item ? item.title ?? (item.place_id ? placeById.get(item.place_id)?.name : null) : null;
  return [dateText(doc.relevant_on), itemName, formatBytes(doc.size_bytes)].filter(Boolean).join(" · ");
}

function NextUp({ doc, onDetails }: { doc: TripDocument; onDetails: () => void }) {
  const { hrefOf, cached } = useDocuments();
  const href = hrefOf(doc);
  const sub = useSubtitle(doc);
  return (
    <section aria-label={doc.title} className="flex flex-col gap-3 rounded-2xl bg-ink p-4 text-white">
      <div className="flex items-center justify-between gap-2">
        <span className="text-[13px] font-medium text-[#C9D2E0]">{KIND_ONE[doc.kind]} · {dateText(doc.relevant_on)}</span>
        {cached.has(doc.id) && (
          <span className="inline-flex items-center gap-1 rounded-full bg-teal-tint px-2 py-0.5 text-xs font-medium text-teal-ink">
            <OfflineCheck label="" className="size-3.5" />זמין אופליין
          </span>
        )}
      </div>
      <button type="button" onClick={onDetails} className="text-start">
        <span className="block font-display text-2xl font-bold leading-tight">{doc.title}</span>
        {sub && <span className="mt-1 block text-xs text-[#C9D2E0]">{sub}</span>}
      </button>
      <OpenLink doc={doc} href={href} className="h-12 bg-teal text-white">
        {doc.kind === "flight" ? "פתיחת כרטיס העלייה" : "פתיחת המסמך"}
      </OpenLink>
    </section>
  );
}

function DocRow({ doc, onOpen }: { doc: TripDocument; onOpen: () => void }) {
  const { cached, caching } = useDocuments();
  const sub = useSubtitle(doc);
  const sensitive = doc.is_sensitive;
  return (
    <button type="button" onClick={onOpen}
      className={`flex min-h-16 w-full items-center gap-3 rounded-xl p-3 text-start ${
        sensitive ? "bg-sun-tint text-sun-ink" : "border border-line bg-surface"}`}>
      <KindTile kind={sensitive ? "passport" : doc.kind} />
      <span className="min-w-0 flex-1">
        <span className="block truncate font-bold">{doc.title}{sensitive && " · מוגן"}</span>
        <span className={`block truncate text-xs ${sensitive ? "" : "text-muted"}`}>
          {sub || (sensitive ? "נפתח אחרי אישור" : " ")}
        </span>
      </span>
      {caching.has(doc.id) ? (
        <span role="img" aria-label="נשמר לשימוש אופליין" className="size-4 flex-none animate-spin rounded-full border-2 border-teal-ink border-t-transparent" />
      ) : cached.has(doc.id) ? (
        <OfflineCheck className="text-teal-ink" />
      ) : (
        <svg aria-hidden="true" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2"
          strokeLinecap="round" strokeLinejoin="round" className="flex-none text-muted"><path d="M14 6l-6 6 6 6" /></svg>
      )}
    </button>
  );
}

function OpenLink({ doc, href, className, children }: { doc: TripDocument; href: string | null; className: string; children: React.ReactNode }) {
  if (!href) {
    return (
      <span className={`flex items-center justify-center rounded-xl px-4 text-sm font-bold opacity-50 ${className}`}>
        לא שמור במכשיר · דרוש חיבור
      </span>
    );
  }
  return (
    <a href={href} target="_blank" rel="noopener" aria-label={`פתיחת ${doc.title}`}
      className={`flex items-center justify-center rounded-xl px-4 font-bold ${className}`}>
      {children}
    </a>
  );
}

/** Bottom sheet with a preview and the actions for one document. */
function DocSheet({ doc, onClose }: { doc: TripDocument | null; onClose: () => void }) {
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
    <dialog ref={ref} onClose={onClose} aria-label={doc?.title ?? "מסמך"}
      className="m-0 mt-auto w-full max-w-none rounded-t-2xl bg-surface p-0 text-ink backdrop:bg-ink/40 md:m-auto md:max-w-md md:rounded-2xl">
      {doc && (
        <div className="flex flex-col gap-4 p-4 pb-[calc(16px+env(safe-area-inset-bottom))]">
          <div className="flex items-center gap-3">
            <KindTile kind={doc.kind} />
            <div className="min-w-0 flex-1">
              <h2 className="truncate font-display text-lg font-bold">{doc.title}</h2>
              <p className="text-xs text-muted">{KIND_ONE[doc.kind]}{doc.relevant_on && ` · ${dateText(doc.relevant_on)}`}</p>
            </div>
            <button type="button" onClick={onClose} aria-label="סגירה" className="flex size-11 items-center justify-center rounded-xl text-muted">
              <svg aria-hidden="true" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round"><path d="M6 6l12 12M18 6L6 18" /></svg>
            </button>
          </div>

          {hidden ? (
            <button type="button" onClick={() => setRevealed(true)}
              className="flex h-12 items-center justify-center gap-2 rounded-xl bg-sun-tint font-bold text-sun-ink">
              מסמך רגיש · הצגה
            </button>
          ) : (
            <>
              {isImage && href && (
                // eslint-disable-next-line @next/next/no-img-element -- signed or offline URL, not optimizable
                <img src={href} alt={doc.title} className="max-h-[50dvh] w-full rounded-xl border border-line object-contain" />
              )}
              <OpenLink doc={doc} href={href} className="h-12 bg-teal text-white">פתיחה</OpenLink>
            </>
          )}

          <label className="flex min-h-12 items-center justify-between gap-3 rounded-xl border border-line px-3">
            <span>
              <span className="block font-medium">זמין אופליין</span>
              <span className="block text-xs text-muted">
                {caching.has(doc.id) ? "נשמר במכשיר…" : cached.has(doc.id) ? "שמור במכשיר הזה" : "יישמר בשני הטלפונים"}
              </span>
            </span>
            <input type="checkbox" role="switch" checked={doc.available_offline} disabled={!online}
              onChange={(e) => setOffline(doc, e.target.checked)} className="size-5 accent-teal" />
          </label>

          {confirmDelete ? (
            <div className="flex gap-2">
              <button type="button" onClick={async () => { onClose(); await remove(doc); }}
                className="h-12 flex-1 rounded-xl bg-[#B4441C] font-bold text-white">מחיקה לצמיתות</button>
              <button type="button" onClick={() => setConfirmDelete(false)}
                className="h-12 flex-1 rounded-xl border border-line font-medium">ביטול</button>
            </div>
          ) : (
            <button type="button" onClick={() => setConfirmDelete(true)} disabled={!online}
              className="h-11 rounded-xl text-sm font-medium text-[#B4441C] disabled:opacity-40">מחיקת המסמך</button>
          )}
        </div>
      )}
    </dialog>
  );
}
