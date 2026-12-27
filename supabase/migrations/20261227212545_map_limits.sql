-- Per-person limits on place search and routes, and one more shared limit.
--
-- The app's monthly limits at HERE were shared by everyone with no share per person, so one person
-- could use up the month for all. Now each person also has a daily and a monthly limit.
--
-- Nominatim (OpenStreetMap) is no longer used: it allows one request a second for a whole app.
-- HERE's Geocode service takes its place and is counted as 'geocode'.
--
-- HERE's free amounts a month: 5,000 Discover searches ('search'), 30,000 geocodes, 5,000 transit
-- routes, 30,000 walk/car routes ('routing'). The app stops at 90% of each.

-- Read on every call, so a change from the SQL editor works at once, with no deploy:
--   update map_limits set person_day = 100 where service = 'search';
create table map_limits (
  service text primary key,
  app_month integer not null check (app_month >= 0),
  person_day integer not null check (person_day >= 0),
  person_month integer not null check (person_month >= 0)
);
insert into map_limits (service, app_month, person_day, person_month) values
  ('search', 4500, 60, 150),
  ('geocode', 27000, 100, 400),
  ('transit', 4500, 50, 200),
  ('routing', 27000, 150, 600);

alter table route_usage drop constraint route_usage_service_check;
alter table route_usage add constraint route_usage_service_fkey foreign key (service) references map_limits (service);

-- How many calls each person made on each day (UTC). Only counts, never what was searched. Rows
-- from before this month are deleted by the person's next call.
create table map_uses (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null,
  service text not null references map_limits (service),
  calls integer not null,
  primary key (user_id, day, service)
);

-- No policies: both are only touched through the functions below and the SQL editor.
alter table map_limits enable row level security;
alter table map_uses enable row level security;
revoke all on table map_limits, map_uses from anon, authenticated;

-- Counts one call against the app's month. False when the month is used up. Imports call it
-- directly: they run without a signed-in user and have limits of their own.
create function claim_app_map_call(p_service text)
returns boolean language plpgsql volatile security definer set search_path = '' as $$
declare
  cap integer := (select app_month from public.map_limits where service = p_service);
  used integer;
begin
  if coalesce(cap, 0) = 0 then return false; end if;
  insert into public.route_usage as u (month, service, calls)
  values (date_trunc('month', now() at time zone 'utc')::date, p_service, 1)
  on conflict (month, service) do update set calls = u.calls + 1 where u.calls < cap
  returning calls into used;
  return used is not null;
end $$;

-- Counts one call by the signed-in person. Answers 'ok', or who has none left: 'person' or 'app'.
-- A refused call is not counted.
create function claim_map_call(p_service text)
returns text language plpgsql volatile security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  today date := (now() at time zone 'utc')::date;
  month_start date := date_trunc('month', now() at time zone 'utc')::date;
  l public.map_limits;
  used_today integer;
  used_month integer;
begin
  if me is null then raise exception 'not signed in' using errcode = '42501'; end if;
  select * into l from public.map_limits where service = p_service;
  if not found then raise exception 'unknown service'; end if;

  -- Calls made at once must not all take the last one.
  perform pg_advisory_xact_lock(hashtextextended('map-person:' || me, 0));
  delete from public.map_uses where user_id = me and day < month_start;
  select coalesce(sum(calls) filter (where day = today), 0), coalesce(sum(calls), 0)
    into used_today, used_month
    from public.map_uses where user_id = me and service = p_service;
  if used_today >= l.person_day or used_month >= l.person_month then return 'person'; end if;

  if not public.claim_app_map_call(p_service) then return 'app'; end if;
  insert into public.map_uses as u (user_id, day, service, calls) values (me, today, p_service, 1)
    on conflict (user_id, day, service) do update set calls = u.calls + 1;
  return 'ok';
end $$;

-- The version of the website from before this migration still calls this one. It keeps the same
-- limits, so calling it directly gets nobody around them.
create or replace function claim_route_call(p_service text)
returns boolean language sql volatile security definer set search_path = '' as $$
  select public.claim_map_call(p_service) = 'ok'
$$;

create or replace function route_usage_this_month()
returns table (service text, calls integer, cap integer) language sql stable security definer set search_path = '' as $$
  select l.service, coalesce(u.calls, 0), l.app_month
  from public.map_limits l
  left join public.route_usage u
    on u.service = l.service and u.month = date_trunc('month', now() at time zone 'utc')::date
$$;

revoke all on function claim_app_map_call(text) from public, anon, authenticated;
revoke all on function claim_map_call(text) from public, anon;
grant execute on function claim_app_map_call(text) to service_role;
grant execute on function claim_map_call(text) to authenticated;
