-- Where the group sleeps: one row per booked hotel or apartment, entered on the לינה tab.
--
-- A stay covers the nights from check_in up to (not including) check_out. kind 'transit' is a
-- night spent on a flight, train or bus: it covers the night on the nights bar but is not a hotel.
-- stop_index points into trips.stops (which city it is in); null when the trip has one city or the
-- city is unknown. The schedule, map, expenses and documents read stays; nothing copies them.

create table stays (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references trips (id) on delete cascade,
  kind text not null default 'hotel' check (kind in ('hotel', 'transit')),
  name text not null check (length(name) between 1 and 200),
  stop_index integer check (stop_index between 0 and 11),
  address text check (length(address) <= 300),
  lat double precision check (lat between -90 and 90),
  lng double precision check (lng between -180 and 180),
  check_in date not null,
  check_out date not null,
  check_in_time time,
  check_out_time time,
  confirmation text check (length(confirmation) <= 100),
  provider text check (length(provider) <= 60),
  url text check (length(url) <= 2000),
  phone text check (length(phone) <= 40),
  price numeric(12, 2) check (price > 0),
  currency text check (currency ~ '^[A-Z]{3}$'),
  payment text check (payment in ('paid', 'at_property')),
  free_cancel_until date,
  notes text check (length(notes) <= 2000),
  created_by uuid references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now(),
  check (check_out > check_in),
  check ((price is null) = (currency is null))
);
create index on stays (trip_id, check_in);

alter table stays enable row level security;
create policy "members all" on stays for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));

alter publication supabase_realtime add table stays;

-- The hotel's expense and its confirmation PDF point back at it.
alter table expenses add column stay_id uuid references stays (id) on delete set null;
alter table documents add column stay_id uuid references stays (id) on delete set null;
create index on documents (stay_id) where stay_id is not null;

-- One expense per hotel: the app creates it when a hotel is saved as paid.
create unique index expenses_one_per_stay on expenses (stay_id) where stay_id is not null;
