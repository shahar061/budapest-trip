-- Phase 2: video import.

-- A short Hebrew title from the model, and where an uploaded file sits until the pipeline deletes it.
alter table video_imports
  add column title text,
  add column storage_path text;

-- The model's location hint ("near the basilica") and which map entry the matcher picked,
-- e.g. "osm:node/123" now, or a Google place id later.
alter table video_place_candidates
  add column area_hint text,
  add column match_ref text;

-- Uploaded videos: private, stored under <trip_id>/<file>, deleted once processed.
-- 50 MB is the Supabase free-plan cap for a standard upload.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
  values ('videos', 'videos', false, 52428800, array['video/*']);

create policy "members read videos" on storage.objects for select
  using (bucket_id = 'videos' and is_trip_member(((storage.foldername(name))[1])::uuid));
create policy "members upload videos" on storage.objects for insert
  with check (bucket_id = 'videos' and is_trip_member(((storage.foldername(name))[1])::uuid));
create policy "members delete videos" on storage.objects for delete
  using (bucket_id = 'videos' and is_trip_member(((storage.foldername(name))[1])::uuid));
