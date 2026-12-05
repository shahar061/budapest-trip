-- Any destination: each trip stores where it goes, its timezone and its currencies, instead of
-- the app assuming Budapest. Currencies become free ISO 4217 codes instead of a fixed enum.

-- Currencies ------------------------------------------------------------------

alter table trips alter column local_currency drop default;
alter table trips alter column home_currency drop default;
alter table trips alter column local_currency type text using local_currency::text;
alter table trips alter column home_currency type text using home_currency::text;
alter table trips alter column home_currency set default 'ILS';
alter table trips add constraint trips_local_currency_iso check (local_currency ~ '^[A-Z]{3}$');
alter table trips add constraint trips_home_currency_iso check (home_currency ~ '^[A-Z]{3}$');

alter table expenses alter column currency type text using currency::text;
alter table expenses add constraint expenses_currency_iso check (currency ~ '^[A-Z]{3}$');
-- Rates like IDR→EUR (~0.00006) need more than 6 decimals to stay accurate.
alter table expenses alter column rate_to_home type numeric(20, 10);

drop type currency_code;

-- Destination -----------------------------------------------------------------

alter table trips
  add column destination text,
  add column country_code text check (country_code ~ '^[A-Z]{2}$'),
  add column lat double precision,
  add column lng double precision,
  -- west, south, east, north. Place search prefers results inside it.
  add column bbox double precision[] check (bbox is null or array_length(bbox, 1) = 4),
  add column timezone text not null default 'UTC';

-- Every trip so far went to Budapest.
update trips set
  destination = 'Budapest',
  country_code = 'HU',
  lat = 47.4979,
  lng = 19.0402,
  bbox = array[18.92, 47.35, 19.34, 47.62],
  timezone = 'Europe/Budapest'
where destination is null;

alter table trips alter column destination set not null;
alter table trips alter column lat set not null;
alter table trips alter column lng set not null;

-- Members may update their trip directly (RLS). Keep what the app relies on valid: an unknown
-- timezone would break every screen, and a new home currency would make every stored
-- rate_to_home wrong, so it is fixed once the trip has expenses.
create function check_trip_settings() returns trigger
language plpgsql set search_path = '' as $$
begin
  perform now() at time zone new.timezone;
  if tg_op = 'UPDATE' and new.home_currency is distinct from old.home_currency
     and exists (select 1 from public.expenses e where e.trip_id = new.id) then
    raise exception 'home currency cannot change once the trip has expenses';
  end if;
  return new;
end $$;

create trigger trips_check_settings before insert or update on trips
  for each row execute function check_trip_settings();

-- Trip creation ---------------------------------------------------------------

-- The new create_trip takes the destination. It no longer adds the Budapest starter places:
-- those only made sense for Budapest, and existing trips keep theirs.
drop function create_trip(text, date, date);

create function create_trip(
  p_name text,
  p_start date,
  p_end date,
  p_destination text,
  p_country_code text,
  p_lat double precision,
  p_lng double precision,
  p_bbox double precision[],
  p_timezone text,
  p_local_currency text,
  p_home_currency text
)
returns uuid language plpgsql security definer set search_path = '' as $$
declare t uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  insert into public.trips (
    name, start_date, end_date, destination, country_code, lat, lng, bbox, timezone,
    local_currency, home_currency, created_by
  ) values (
    p_name, p_start, p_end, p_destination, upper(p_country_code), p_lat, p_lng, p_bbox, p_timezone,
    upper(p_local_currency), upper(p_home_currency), auth.uid()
  ) returning id into t;
  insert into public.trip_members (trip_id, user_id) values (t, auth.uid());
  return t;
end $$;

revoke execute on function create_trip from public, anon;
grant execute on function create_trip to authenticated;
