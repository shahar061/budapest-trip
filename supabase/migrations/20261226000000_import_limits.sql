-- Free import limits: 5 per trip, and 10 per person in any 12 months.
--
-- Imports cost money (the downloaders, the model, map search). A run is counted when it starts and
-- given back if it fails, so only imports that worked use up the allowance. The count is kept here
-- rather than read from video_imports, because members can edit and delete those rows.
--
-- Everything below is for the web app's service role only: no policies, no grants to users.

-- Trips with unlimited imports. Every trip that exists today gets one; a Trip Pass will add more.
create table trip_unlocks (
  trip_id uuid primary key references trips (id) on delete cascade,
  source text not null check (source in ('early')),
  created_at timestamptz not null default now()
);
alter table trip_unlocks enable row level security;

insert into trip_unlocks (trip_id, source) select id, 'early' from trips;

-- One row per counted run. Deleting a trip or an account doesn't reset the other one's count.
create table import_uses (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid references trips (id) on delete set null,
  user_id uuid references auth.users (id) on delete set null,
  finished boolean not null default false,
  created_at timestamptz not null default now()
);
create index on import_uses (trip_id);
create index on import_uses (user_id, created_at);
alter table import_uses enable row level security;

-- How much of the allowance is used. A run that never finished stops counting after 10 minutes:
-- its function (5 minutes at most) died without reporting back.
create function import_allowance(p_trip uuid, p_user uuid)
returns table (unlimited boolean, trip_used integer, trip_limit integer, person_used integer, person_limit integer)
language sql stable security definer set search_path = '' as $$
  select
    exists (select 1 from public.trip_unlocks u where u.trip_id = p_trip),
    (select count(*)::integer from public.import_uses u
      where u.trip_id = p_trip and (u.finished or u.created_at > now() - interval '10 minutes')),
    5,
    (select count(*)::integer from public.import_uses u
      where u.user_id = p_user and u.created_at > now() - interval '12 months'
        and (u.finished or u.created_at > now() - interval '10 minutes')),
    10
$$;

-- Takes one import from the allowance. `refused` is 'trip' or 'person' when there is none left;
-- both columns are null on an unlimited trip, where nothing is counted.
create function claim_import(p_trip uuid, p_user uuid)
returns table (use_id uuid, refused text)
language plpgsql volatile security definer set search_path = '' as $$
declare
  a record;
begin
  -- Two imports started at once must not both take the last one. Always the trip first, then the
  -- person, so two claims can't wait for each other.
  perform pg_advisory_xact_lock(hashtextextended('import-trip:' || p_trip, 0));
  perform pg_advisory_xact_lock(hashtextextended('import-person:' || p_user, 0));

  select * into a from public.import_allowance(p_trip, p_user);
  if a.unlimited then
    return query select null::uuid, null::text;
  elsif a.trip_used >= a.trip_limit then
    return query select null::uuid, 'trip'::text;
  elsif a.person_used >= a.person_limit then
    return query select null::uuid, 'person'::text;
  else
    return query
      insert into public.import_uses (trip_id, user_id) values (p_trip, p_user)
      returning id, null::text;
  end if;
end $$;

-- Settles a run: a success stays counted, a failure is given back.
create function finish_import(p_use uuid, p_ok boolean)
returns void language plpgsql volatile security definer set search_path = '' as $$
begin
  if p_ok then
    update public.import_uses set finished = true where id = p_use;
  else
    delete from public.import_uses where id = p_use;
  end if;
end $$;

revoke all on table trip_unlocks, import_uses from anon, authenticated;
revoke all on function import_allowance(uuid, uuid) from public, anon, authenticated;
revoke all on function claim_import(uuid, uuid) from public, anon, authenticated;
revoke all on function finish_import(uuid, boolean) from public, anon, authenticated;
grant execute on function import_allowance(uuid, uuid) to service_role;
grant execute on function claim_import(uuid, uuid) to service_role;
grant execute on function finish_import(uuid, boolean) to service_role;
