"use client";

import { useTranslations } from "next-intl";
import { createContext, use, useCallback, useEffect, useMemo, useState } from "react";
import { isTextImport, type Place, type VideoCandidate, type VideoImport } from "@trip/core";
import { createClient } from "@/lib/supabase/client";
import { useAiPermission } from "./ai-permission";

/** An import still "working" after this long lost its function (timeout or deploy). */
const STUCK_AFTER_MS = 6 * 60 * 1000;
const MAX_UPLOAD_BYTES = 50 * 1024 * 1024;

type Row = { id: string };

type Videos = {
  tripId: string;
  imports: VideoImport[];
  candidatesOf: (videoId: string) => VideoCandidate[];
  /** Status as the UI should show it: a long-silent import counts as failed. */
  isStuck: (v: VideoImport) => boolean;
  importLink: (url: string) => Promise<string | null>;
  importFile: (file: File) => Promise<string | null>;
  /** Pasted text. With `replaceId`, it replaces an article that couldn't be read. */
  importText: (text: string, replaceId?: string) => Promise<string | null>;
  retry: (videoId: string) => Promise<void>;
  /** Adds the given candidates to the pool; returns the places that were added. */
  addToPool: (candidateIds: string[]) => Promise<Place[]>;
  error: string | null;
  clearError: () => void;
};

const Ctx = createContext<Videos | null>(null);

export function useVideos(): Videos {
  const v = use(Ctx);
  if (!v) throw new Error("useVideos must be used inside <VideosProvider>");
  return v;
}

function upsert<T extends Row>(list: T[], row: T): T[] {
  const i = list.findIndex((r) => r.id === row.id);
  if (i === -1) return [...list, row];
  const next = list.slice();
  next[i] = { ...next[i], ...row };
  return next;
}

async function postImport(tripId: string, body: unknown): Promise<{ id?: string; error?: string }> {
  const res = await fetch(`/api/trips/${tripId}/videos`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  const json = (await res.json().catch(() => ({}))) as { id?: string; error?: string };
  if (!res.ok) return { error: json.error };
  return json;
}

/** Imports and their place candidates, kept live through Realtime while the pipeline runs. */
export function VideosProvider({
  tripId,
  initialImports,
  initialCandidates,
  children,
}: {
  tripId: string;
  initialImports: VideoImport[];
  initialCandidates: VideoCandidate[];
  children: React.ReactNode;
}) {
  const t = useTranslations("imports");
  const tc = useTranslations("common");
  const supabase = useMemo(() => createClient(), []);
  const [imports, setImports] = useState(initialImports);
  const [candidates, setCandidates] = useState(initialCandidates);
  const [error, setError] = useState<string | null>(null);
  const [now, setNow] = useState(() => Date.now());
  const { ensureAllowed, dialog } = useAiPermission(setError);

  useEffect(() => {
    const filter = `trip_id=eq.${tripId}`;
    const channel = supabase
      .channel(`videos:${tripId}`)
      .on("postgres_changes", { event: "*", schema: "public", table: "video_imports", filter }, (p) => {
        if (p.eventType === "DELETE") {
          const id = (p.old as Partial<Row>).id;
          if (id) setImports((l) => l.filter((r) => r.id !== id));
        } else setImports((l) => upsert(l, p.new as VideoImport));
      })
      .on("postgres_changes", { event: "*", schema: "public", table: "video_place_candidates", filter }, (p) => {
        if (p.eventType === "DELETE") {
          const id = (p.old as Partial<Row>).id;
          if (id) setCandidates((l) => l.filter((r) => r.id !== id));
        } else setCandidates((l) => upsert(l, p.new as VideoCandidate));
      })
      // Retries delete old candidates; DELETE events can't be filtered, so match by id above.
      .on("postgres_changes", { event: "DELETE", schema: "public", table: "video_place_candidates" }, (p) => {
        const id = (p.old as Partial<Row>).id;
        if (id) setCandidates((l) => l.filter((r) => r.id !== id));
      })
      .subscribe();
    return () => {
      supabase.removeChannel(channel);
    };
  }, [supabase, tripId]);

  // Re-check for stuck imports once a minute.
  useEffect(() => {
    const t = setInterval(() => setNow(Date.now()), 60_000);
    return () => clearInterval(t);
  }, []);

  const sorted = useMemo(() => imports.slice().sort((a, b) => b.created_at.localeCompare(a.created_at)), [imports]);

  const candidatesOf = useCallback(
    (videoId: string) =>
      candidates.filter((c) => c.video_id === videoId).sort((a, b) => a.created_at.localeCompare(b.created_at)),
    [candidates],
  );

  const isStuck = useCallback(
    (v: VideoImport) => v.status !== "ready" && v.status !== "failed" && now - Date.parse(v.updated_at) > STUCK_AFTER_MS,
    [now],
  );

  const start = useCallback(
    async (body: unknown) => {
      if (!(await ensureAllowed())) return null;
      const r = await postImport(tripId, body);
      if (r.error || !r.id) {
        setError(r.error ?? t("somethingWrong"));
        return null;
      }
      // Realtime delivers the row too; fetch it now so the list updates even if the socket lags.
      const { data } = await supabase.from("video_imports").select("*").eq("id", r.id).single();
      if (data) setImports((l) => upsert(l, data as VideoImport));
      return r.id;
    },
    [supabase, tripId, ensureAllowed, t],
  );

  const value: Videos = {
    tripId,
    imports: sorted,
    candidatesOf,
    isStuck,
    error,
    clearError: () => setError(null),

    importLink: (url) => start({ url }),

    importText: (text, replaceId) => start(replaceId ? { text, retryId: replaceId } : { text }),

    importFile: async (file) => {
      if (!file.type.startsWith("video/")) {
        setError(t("notVideo"));
        return null;
      }
      if (file.size > MAX_UPLOAD_BYTES) {
        setError(t("tooLarge"));
        return null;
      }
      // Asked before the upload, so a "no" leaves no file behind.
      if (!(await ensureAllowed())) return null;
      const ext = (file.name.split(".").pop() ?? "mp4").toLowerCase().replace(/[^a-z0-9]/g, "") || "mp4";
      const path = `${tripId}/${crypto.randomUUID()}.${ext}`;
      // Straight from the browser to private storage: no 4.5 MB function body limit.
      const { error: upErr } = await supabase.storage.from("videos").upload(path, file, { contentType: file.type });
      if (upErr) {
        console.error("video upload failed", { tripId, error: upErr.message });
        setError(tc("uploadFailed"));
        return null;
      }
      return start({ storagePath: path });
    },

    retry: async (videoId) => {
      await start({ retryId: videoId });
    },

    addToPool: async (candidateIds) => {
      const chosen = candidates.filter((c) => candidateIds.includes(c.id) && c.status !== "accepted");
      const added: Place[] = [];
      for (const c of chosen) {
        const video = imports.find((v) => v.id === c.video_id);
        const { data: place, error: err } = await supabase
          .from("places")
          .insert({
            trip_id: tripId,
            name: c.matched_name ?? c.name,
            category: c.category,
            address: c.address,
            lat: c.lat,
            lng: c.lng,
            notes: c.quote,
            url: video?.url ?? null,
            source: video && isTextImport(video.platform) ? "article" : "video",
            source_video_id: c.video_id,
          })
          .select()
          .single();
        if (err || !place) {
          console.error("add candidate to pool failed", { tripId, candidateId: c.id, error: err?.message });
          setError(tc("saveFailed"));
          break;
        }
        const patch = { status: "accepted" as const, place_id: place.id };
        setCandidates((l) => upsert(l, { ...c, ...patch }));
        await supabase.from("video_place_candidates").update(patch).eq("id", c.id);
        added.push(place as Place);
      }
      return added;
    },
  };

  return (
    <Ctx value={value}>
      {children}
      {dialog}
      {error && (
        <div role="alert" className="fixed inset-x-4 bottom-24 z-50 mx-auto flex max-w-md items-center justify-between gap-3 rounded-xl bg-ink px-4 py-3 text-sm text-white shadow-float md:bottom-6">
          {error}
          <button type="button" onClick={() => setError(null)} className="font-bold text-sun">{tc("close")}</button>
        </div>
      )}
    </Ctx>
  );
}
