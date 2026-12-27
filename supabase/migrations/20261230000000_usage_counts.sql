-- Usage counts: are people coming back, which screens they open, and the launch measure, new trips
-- that reach a third import. All of it stays in this database.
--
-- Everything is read from the SQL editor only (select * from usage_weekly()). The app can add to
-- the counts through record_usage() and read nothing.

-- One row per person, device kind and day they opened the app. Kept 13 months (purge_usage()).
create table app_days (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  platform text not null check (platform in ('ios', 'android')),
  -- The last one opened that day.
  version text not null check (version ~ '^[0-9.]{1,20}$'),
  primary key (user_id, day, platform)
);
create index on app_days (day);
alter table app_days enable row level security;

-- How many times each screen was opened in a day, by everyone together. Holds nobody's id.
create table screen_opens (
  day date not null,
  platform text not null check (platform in ('ios', 'android')),
  screen text not null,
  opens bigint not null check (opens > 0),
  primary key (day, platform, screen)
);
alter table screen_opens enable row level security;

-- One row per trip: when it was made, and how many imports worked. Kept apart from video_imports,
-- whose rows members can delete. Deleting the trip leaves a date and a number that lead nowhere,
-- so the measure doesn't improve when people delete trips.
create table trip_usage (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid unique references trips (id) on delete set null,
  created_at timestamptz not null default now(),
  imports integer not null default 0
);
create index on trip_usage (created_at);
alter table trip_usage enable row level security;

-- Imports that worked before today: every import with a finished reading. A link the user only
-- attached to a place (addToPlace in the app) is saved as ready too, but was never updated.
insert into trip_usage (trip_id, created_at, imports)
  select t.id, t.created_at,
         (select count(*) from video_imports v
           where v.trip_id = t.id and v.status = 'ready' and v.updated_at > v.created_at + interval '1 second')
  from trips t;

create function count_new_trip() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.trip_usage (trip_id, created_at) values (new.id, new.created_at);
  return null;
end $$;
create trigger trips_count after insert on trips for each row execute function count_new_trip();

create function count_finished_import() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  update public.trip_usage set imports = imports + 1 where trip_id = new.trip_id;
  return null;
end $$;
create trigger video_imports_count after update of status on video_imports for each row
  when (new.status = 'ready' and old.status <> 'ready') execute function count_finished_import();

-- The app calls this when it opens, and when it goes to the background with the screens opened
-- since the last call: {"map": 3, "expenses": 1}. Names it doesn't know are dropped, so nothing
-- else can be stored here. A new screen needs its name added.
create function record_usage(p_platform text, p_version text, p_screens jsonb default '{}'::jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare
  today constant date := (now() at time zone 'utc')::date;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;

  insert into public.app_days as d (user_id, day, platform, version)
    values (auth.uid(), today, p_platform, p_version)
    on conflict (user_id, day, platform) do update set version = excluded.version
    where d.version <> excluded.version;

  -- In a fixed order, so two phones reporting at once can't wait for each other.
  insert into public.screen_opens as s (day, platform, screen, opens)
    select today, p_platform, e.key, least((e.value #>> '{}')::numeric, 1000)::bigint
    from jsonb_each(case when jsonb_typeof(p_screens) = 'object' then p_screens else '{}'::jsonb end) e
    where e.key in (
        'trips', 'new', 'share', 'settings', 'trash', 'home', 'today', 'pool', 'map', 'more',
        'expenses', 'checklist', 'stays', 'travelers', 'timeline', 'notifications', 'documents', 'imports'
      )
      and jsonb_typeof(e.value) = 'number' and (e.value #>> '{}')::numeric >= 1
    order by e.key
    on conflict (day, platform, screen) do update set opens = s.opens + excluded.opens;
end $$;

-- One row per week (from Monday, UTC), latest first. The last three columns follow the trips made
-- in that week, so a recent week's percentage still grows.
create function usage_weekly()
returns table (
  week date, people integer, new_accounts integer, new_trips integer,
  trips_with_import integer, trips_with_3_imports integer, percent_with_3_imports numeric
)
language sql stable security definer set search_path = '' as $$
  with days as (
    select date_trunc('week', d.day)::date as week, count(distinct d.user_id)::integer as people
    from public.app_days d group by 1
  ), accounts as (
    select date_trunc('week', u.created_at at time zone 'utc')::date as week, count(*)::integer as n
    from auth.users u group by 1
  ), made as (
    select date_trunc('week', t.created_at at time zone 'utc')::date as week, count(*)::integer as n,
           (count(*) filter (where t.imports >= 1))::integer as one,
           (count(*) filter (where t.imports >= 3))::integer as three
    from public.trip_usage t group by 1
  )
  select week, coalesce(days.people, 0), coalesce(accounts.n, 0), coalesce(made.n, 0),
         coalesce(made.one, 0), coalesce(made.three, 0), round(100.0 * made.three / made.n, 1)
  from days full join accounts using (week) full join made using (week)
  order by week desc;
$$;

-- The website's daily cleanup calls this.
create function purge_usage() returns void
language sql volatile security definer set search_path = '' as $$
  delete from public.app_days where day < (now() at time zone 'utc')::date - interval '13 months'
$$;

revoke all on table app_days, screen_opens, trip_usage from anon, authenticated;
revoke all on function count_new_trip(), count_finished_import() from public, anon, authenticated;
revoke all on function record_usage(text, text, jsonb) from public, anon;
grant execute on function record_usage(text, text, jsonb) to authenticated;
revoke all on function usage_weekly(), purge_usage() from public, anon, authenticated;
grant execute on function usage_weekly(), purge_usage() to service_role;
