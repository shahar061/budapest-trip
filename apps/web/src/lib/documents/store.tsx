"use client";

import { useTranslations } from "next-intl";
import { createContext, use, useCallback, useEffect, useMemo, useRef, useState } from "react";
import { DOCUMENT_MAX_BYTES, type NewDocument, type TripDocument } from "@trip/core";
import { createClient } from "@/lib/supabase/client";
import { cacheDoc, cachedDocIds, offlineDocUrl, uncacheDoc, warmPages } from "@/lib/offline/docs-cache";
import { tripPath } from "@/lib/trip-path";
import { useOnline } from "@/lib/offline/use-online";

const BUCKET = "documents";
/** Signed URLs live an hour; refresh them well before that. */
const SIGNED_TTL_S = 60 * 60;
const REFRESH_MS = 45 * 60 * 1000;
/** The trip screens that list the documents, saved again for offline use when a document changes. */
const SHOWN_ON = ["/documents", "/stays"];

type Documents = {
  docs: TripDocument[];
  /** Ids stored on this device for offline use. */
  cached: Set<string>;
  /** Ids being downloaded for offline use right now. */
  caching: Set<string>;
  /** Where to open a document: the offline copy when this device has one, else a signed URL. Null while unknown or offline. */
  hrefOf: (doc: TripDocument) => string | null;
  upload: (file: File, meta: NewDocument) => Promise<boolean>;
  remove: (doc: TripDocument) => Promise<void>;
  setOffline: (doc: TripDocument, on: boolean) => Promise<void>;
  error: string | null;
  clearError: () => void;
};

const Ctx = createContext<Documents | null>(null);

export function useDocuments(): Documents {
  const v = use(Ctx);
  if (!v) throw new Error("useDocuments must be used inside <DocumentsProvider>");
  return v;
}

function upsert(list: TripDocument[], row: TripDocument): TripDocument[] {
  const i = list.findIndex((r) => r.id === row.id);
  if (i === -1) return [...list, row];
  const next = list.slice();
  next[i] = { ...next[i], ...row };
  return next;
}

const extOf = (name: string) => {
  const m = /\.([a-z0-9]{1,8})$/i.exec(name);
  return m ? `.${m[1].toLowerCase()}` : "";
};

/**
 * The trip's documents on the client. Files go from the browser straight to the private Storage
 * bucket with the user's session (storage policies check the `<trip_id>/` prefix), so uploads never
 * pass through a Vercel function. Realtime keeps both phones in sync, and documents marked
 * "available offline" are copied into Cache Storage on each device.
 */
export function DocumentsProvider({
  tripId,
  initialDocs,
  children,
}: {
  tripId: string;
  initialDocs: TripDocument[];
  children: React.ReactNode;
}) {
  const t = useTranslations("documents");
  const tc = useTranslations("common");
  const supabase = useMemo(() => createClient(), []);
  const online = useOnline();
  const [docs, setDocs] = useState(initialDocs);
  const [signed, setSigned] = useState<Map<string, string>>(new Map());
  const [cached, setCached] = useState<Set<string>>(new Set());
  const [caching, setCaching] = useState<Set<string>>(new Set());
  const [error, setError] = useState<string | null>(null);
  const inFlight = useRef(new Set<string>());

  const fail = useCallback((what: string, err: { message: string }, msg = tc("actionFailed")) => {
    console.error(`${what} failed`, { tripId, error: err.message });
    setError(msg);
  }, [tripId, tc]);

  useEffect(() => {
    const filter = `trip_id=eq.${tripId}`;
    const channel = supabase
      .channel(`docs:${tripId}`)
      .on("postgres_changes", { event: "INSERT", schema: "public", table: "documents", filter }, (p) =>
        setDocs((l) => upsert(l, p.new as TripDocument)))
      .on("postgres_changes", { event: "UPDATE", schema: "public", table: "documents", filter }, (p) =>
        setDocs((l) => upsert(l, p.new as TripDocument)))
      // Delete events can't be filtered and carry only the primary key; removing an unknown id is a no-op.
      .on("postgres_changes", { event: "DELETE", schema: "public", table: "documents" }, (p) => {
        const id = (p.old as { id?: string }).id;
        if (id) setDocs((l) => l.filter((d) => d.id !== id));
      })
      .subscribe();
    return () => {
      supabase.removeChannel(channel);
    };
  }, [supabase, tripId]);

  useEffect(() => {
    cachedDocIds().then(setCached, () => {});
  }, []);

  // Signed URLs for every file, refreshed before they expire. Rendered as plain links so a tap opens
  // the file synchronously (iOS blocks window.open after an await).
  const paths = useMemo(() => docs.map((d) => d.storage_path).sort().join("\n"), [docs]);
  useEffect(() => {
    if (!online || !paths) return;
    let stop = false;
    const load = async () => {
      const list = paths.split("\n");
      const { data, error: err } = await supabase.storage.from(BUCKET).createSignedUrls(list, SIGNED_TTL_S);
      if (stop) return;
      if (err) return fail("sign document urls", err, t("loadFailed"));
      const pairs: [string, string][] = [];
      for (const r of data ?? []) if (r.path && r.signedUrl) pairs.push([r.path, r.signedUrl]);
      setSigned(new Map(pairs));
    };
    load();
    const timer = setInterval(load, REFRESH_MS);
    return () => {
      stop = true;
      clearInterval(timer);
    };
  }, [supabase, paths, online, fail, t]);

  // Bring this device's offline copies in line with the shared "available offline" flags.
  useEffect(() => {
    if (!online) return;
    const wanted = new Set(docs.filter((d) => d.available_offline).map((d) => d.id));
    for (const id of cached) {
      if (!wanted.has(id)) {
        uncacheDoc(id).then(() => setCached((s) => { const n = new Set(s); n.delete(id); return n; }), () => {});
      }
    }
    for (const doc of docs) {
      const url = signed.get(doc.storage_path);
      if (!doc.available_offline || cached.has(doc.id) || !url || inFlight.current.has(doc.id)) continue;
      inFlight.current.add(doc.id);
      setCaching((s) => new Set(s).add(doc.id));
      cacheDoc(doc.id, url, doc.mime_type)
        .then(() => setCached((s) => new Set(s).add(doc.id)))
        .catch((err: Error) => fail("cache document offline", err, t("offlineFailed")))
        .finally(() => {
          inFlight.current.delete(doc.id);
          setCaching((s) => { const n = new Set(s); n.delete(doc.id); return n; });
        });
    }
  }, [docs, signed, cached, online, fail, t]);

  const hrefOf = useCallback(
    (doc: TripDocument) => (cached.has(doc.id) ? offlineDocUrl(doc.id) : online ? signed.get(doc.storage_path) ?? null : null),
    [cached, signed, online],
  );

  const value: Documents = {
    docs,
    cached,
    caching,
    hrefOf,
    error,
    clearError: () => setError(null),

    upload: async (file, meta) => {
      if (file.size > DOCUMENT_MAX_BYTES) {
        setError(t("tooLarge"));
        return false;
      }
      const id = crypto.randomUUID();
      const path = `${tripId}/${id}${extOf(file.name)}`;
      const up = await supabase.storage.from(BUCKET).upload(path, file, { contentType: file.type || undefined });
      if (up.error) {
        fail("upload document file", up.error, tc("uploadFailed"));
        return false;
      }
      const { data: session } = await supabase.auth.getSession();
      const { data, error: err } = await supabase
        .from("documents")
        .insert({
          id,
          trip_id: tripId,
          kind: meta.kind,
          title: meta.title,
          storage_path: path,
          mime_type: file.type || null,
          size_bytes: file.size,
          relevant_on: meta.relevantOn ?? null,
          itinerary_item_id: meta.itineraryItemId ?? null,
          stay_id: meta.stayId ?? null,
          is_sensitive: meta.isSensitive,
          available_offline: meta.availableOffline,
          uploaded_by: session.session?.user.id ?? null,
        })
        .select()
        .single();
      if (err) {
        await supabase.storage.from(BUCKET).remove([path]);
        fail("insert document", err, tc("uploadFailed"));
        return false;
      }
      setDocs((l) => upsert(l, data as TripDocument));
      warmPages(SHOWN_ON.map((s) => tripPath(tripId, s)));
      return true;
    },

    remove: async (doc) => {
      setDocs((l) => l.filter((d) => d.id !== doc.id));
      const { error: err } = await supabase.from("documents").delete().eq("id", doc.id);
      if (err) {
        setDocs((l) => upsert(l, doc));
        return fail("delete document", err);
      }
      const rm = await supabase.storage.from(BUCKET).remove([doc.storage_path]);
      if (rm.error) console.error("delete document file failed", { tripId, path: doc.storage_path, error: rm.error.message });
      await uncacheDoc(doc.id).catch(() => {});
      setCached((s) => { const n = new Set(s); n.delete(doc.id); return n; });
      warmPages(SHOWN_ON.map((s) => tripPath(tripId, s)));
    },

    setOffline: async (doc, on) => {
      setDocs((l) => upsert(l, { ...doc, available_offline: on }));
      const { error: err } = await supabase.from("documents").update({ available_offline: on }).eq("id", doc.id);
      if (err) {
        setDocs((l) => upsert(l, doc));
        return fail("update document offline flag", err);
      }
      warmPages(SHOWN_ON.map((s) => tripPath(tripId, s)));
    },
  };

  return (
    <Ctx value={value}>
      {children}
      {error && (
        <div role="alert" className="fixed inset-x-4 bottom-24 z-50 mx-auto flex max-w-md items-center justify-between gap-3 rounded-xl bg-ink px-4 py-3 text-sm text-white shadow-float md:bottom-6">
          {error}
          <button type="button" onClick={() => setError(null)} className="font-bold text-sun">{tc("close")}</button>
        </div>
      )}
    </Ctx>
  );
}
