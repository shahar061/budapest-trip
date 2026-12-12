-- Getting between a day's stops.
--
-- itinerary_items.travel_mode is how to reach an item from the stop before it. Null means the app
-- picks from the distance (walk when close, else transit).
--
-- route_legs caches what the routing provider (HERE) answered, so each leg is fetched once per trip
-- and both phones see the same answer. `key` is built by the API route from the mode, the rounded
-- coordinates and, for transit, the requested time. Rows are written with the member's own client.

alter table itinerary_items
  add column travel_mode text check (travel_mode in ('walk', 'transit', 'car'));

create table route_legs (
  trip_id uuid not null references trips (id) on delete cascade,
  key text not null check (length(key) <= 200),
  leg jsonb, -- null: the provider had no route (e.g. no transit data for that city)
  created_at timestamptz not null default now(),
  primary key (trip_id, key)
);

alter table route_legs enable row level security;
create policy "members all" on route_legs for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));
