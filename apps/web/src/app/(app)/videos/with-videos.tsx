import { redirect } from "next/navigation";
import type { VideoCandidate, VideoImport } from "@trip/core";
import { createClient } from "@/lib/supabase/server";
import { getCurrentTrip } from "@/lib/trip";
import { VideosProvider } from "@/lib/videos/store";

const IMPORT_COLUMNS =
  "id, trip_id, url, platform, status, title, transcript, language, summary, tips, error, created_at, updated_at";
const CANDIDATE_COLUMNS =
  "id, video_id, trip_id, name, category, quote, area_hint, matched_name, address, lat, lng, match_ref, status, place_id, created_at";

/** Loads the trip's video imports for the client store. Render inside <Suspense>: it reads cookies. */
export async function WithVideos({ children }: { children: React.ReactNode }) {
  const trip = await getCurrentTrip();
  if (!trip) redirect("/setup");
  const supabase = await createClient();
  const [imports, candidates] = await Promise.all([
    supabase.from("video_imports").select(IMPORT_COLUMNS).eq("trip_id", trip.id).order("created_at", { ascending: false }).limit(50),
    supabase.from("video_place_candidates").select(CANDIDATE_COLUMNS).eq("trip_id", trip.id).order("created_at"),
  ]);
  if (imports.error) console.error("load video imports failed", { tripId: trip.id, error: imports.error.message });
  if (candidates.error) console.error("load video candidates failed", { tripId: trip.id, error: candidates.error.message });
  return (
    <VideosProvider
      tripId={trip.id}
      initialImports={(imports.data ?? []) as VideoImport[]}
      initialCandidates={(candidates.data ?? []) as VideoCandidate[]}
    >
      {children}
    </VideosProvider>
  );
}
