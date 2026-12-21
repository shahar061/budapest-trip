-- Deleting a trip, with 30 days to change your mind.
--
-- Only the trip's creator deletes it. A deleted trip keeps every row but is hidden from all its
-- members: is_trip_member() now answers false for it, so every RLS policy, RPC and storage rule
-- built on it hides the trip and its data at once. The creator sees it in "Recently deleted"
-- (deleted_trips()) and can restore it for 30 days. After that the web app's daily cron removes
-- its files from storage and deletes the row, which cascades to everything else.
--
-- Other members leave a trip instead (leave_trip()): that removes only their membership.

alter table trips
  add column deleted_at timestamptz,
  add column deleted_by uuid references auth.users (id);

create index trips_deleted_at_idx on trips (deleted_at) where deleted_at is not null;

-- Same signature, so every policy that calls it picks up the change.
create or replace function is_trip_member(t uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from public.trip_members m
    join public.trips tr on tr.id = m.trip_id
    where m.trip_id = t and m.user_id = auth.uid() and tr.deleted_at is null
  );
$$;

-- Moves the trip to the creator's "Recently deleted". Only its creator may do this.
create function delete_trip(p_trip uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  update public.trips
    set deleted_at = now(), deleted_by = auth.uid()
    where id = p_trip and created_by = auth.uid() and deleted_at is null;
  if not found then raise exception 'only the trip''s creator can delete it'; end if;
end $$;

-- Brings a deleted trip back for everyone in it, within 30 days of deleting it.
create function restore_trip(p_trip uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  update public.trips
    set deleted_at = null, deleted_by = null
    where id = p_trip and created_by = auth.uid()
      and deleted_at is not null and deleted_at > now() - interval '30 days';
  if not found then raise exception 'trip not found in recently deleted'; end if;
end $$;

-- The signed-in user's deleted trips that can still be restored, most recent first.
create function deleted_trips()
returns table (
  id uuid, name text, destination text, start_date date, end_date date, stops jsonb,
  deleted_at timestamptz, purge_at timestamptz
)
language sql stable security definer set search_path = '' as $$
  select t.id, t.name, t.destination, t.start_date, t.end_date, t.stops,
         t.deleted_at, t.deleted_at + interval '30 days'
  from public.trips t
  where t.created_by = auth.uid()
    and t.deleted_at is not null and t.deleted_at > now() - interval '30 days'
  order by t.deleted_at desc;
$$;

-- Removes the signed-in user from a trip. The trip stays for everyone else. Its creator deletes
-- it instead, so a trip always has the one person who can delete or restore it.
create function leave_trip(p_trip uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  if exists (select 1 from public.trips where id = p_trip and created_by = auth.uid()) then
    raise exception 'the trip''s creator deletes the trip instead of leaving it';
  end if;
  delete from public.trip_members where trip_id = p_trip and user_id = auth.uid();
end $$;

revoke execute on function delete_trip, restore_trip, deleted_trips, leave_trip from public, anon;
grant execute on function delete_trip, restore_trip, deleted_trips, leave_trip to authenticated;

-- For the purge cron (service role only): the trips past their 30 days, and each one's files.
-- Supabase refuses SQL deletes from storage.objects, so the cron removes the files through the
-- Storage API and then deletes the trip row.
create function trips_to_purge()
returns table (id uuid)
language sql stable security definer set search_path = '' as $$
  select t.id from public.trips t
  where t.deleted_at is not null and t.deleted_at <= now() - interval '30 days'
  order by t.deleted_at;
$$;

create function trip_storage_files(p_trip uuid)
returns table (bucket_id text, name text)
language sql stable security definer set search_path = '' as $$
  select o.bucket_id, o.name from storage.objects o
  where o.bucket_id in ('documents', 'videos') and (storage.foldername(o.name))[1] = p_trip::text;
$$;

revoke execute on function trips_to_purge, trip_storage_files from public, anon, authenticated;
grant execute on function trips_to_purge, trip_storage_files to service_role;
