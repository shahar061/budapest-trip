-- Several cities per trip (London, Manchester, Liverpool).
--
-- trips.stops holds the route in order: [{destination, countryCode, lat, lng, bbox}, …]. The
-- existing columns keep describing the whole trip, so every screen that reads them keeps working:
-- destination names all the stops, lat/lng/country_code are the first stop's, and bbox covers
-- every stop (the map opens on all of them). Null stops means a trip from before this migration:
-- its one stop is the trip row itself.

alter table trips
  add column stops jsonb check (stops is null or (jsonb_typeof(stops) = 'array' and jsonb_array_length(stops) between 1 and 12));

-- create_trip and update_trip take the stops. Dropped and recreated, since an added parameter
-- makes a new overload and the API could no longer tell them apart.

drop function create_trip(text, date, date, text, text, double precision, double precision, double precision[], text, text, text);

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
  p_home_currency text,
  p_stops jsonb default null
)
returns uuid language plpgsql security definer set search_path = '' as $$
declare t uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  insert into public.trips (
    name, start_date, end_date, destination, country_code, lat, lng, bbox, timezone,
    local_currency, home_currency, stops, created_by
  ) values (
    p_name, p_start, p_end, p_destination, upper(p_country_code), p_lat, p_lng, p_bbox, p_timezone,
    upper(p_local_currency), upper(p_home_currency), p_stops, auth.uid()
  ) returning id into t;
  insert into public.trip_members (trip_id, user_id) values (t, auth.uid());
  return t;
end $$;

revoke execute on function create_trip from public, anon;
grant execute on function create_trip to authenticated;

drop function update_trip(uuid, text, date, date, text, text, double precision, double precision, double precision[], text, text, text, integer);

create function update_trip(
  p_trip uuid,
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
  p_home_currency text,
  p_shift_days integer default 0,
  p_stops jsonb default null
)
returns void language plpgsql set search_path = '' as $$
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;

  update public.trips set
    name = p_name,
    start_date = p_start,
    end_date = p_end,
    destination = p_destination,
    country_code = upper(p_country_code),
    lat = p_lat,
    lng = p_lng,
    bbox = p_bbox,
    timezone = p_timezone,
    local_currency = upper(p_local_currency),
    home_currency = upper(p_home_currency),
    stops = p_stops
  where id = p_trip;
  if not found then raise exception 'trip not found'; end if;

  if coalesce(p_shift_days, 0) <> 0 then
    update public.itinerary_items set day = day + p_shift_days where trip_id = p_trip;
  end if;

  with outside as (
    select
      id,
      day < p_start as early,
      row_number() over (partition by day < p_start order by day, sort_order) as n,
      count(*) over (partition by day < p_start) as total
    from public.itinerary_items
    where trip_id = p_trip and (day < p_start or day > p_end)
  ),
  edges as (
    select
      min(sort_order) filter (where day = p_start) as first_min,
      max(sort_order) filter (where day = p_end) as last_max
    from public.itinerary_items
    where trip_id = p_trip
  )
  update public.itinerary_items i set
    day = case when o.early then p_start else p_end end,
    sort_order = case
      when o.early then coalesce(e.first_min, 0) - 1000 * (o.total - o.n + 1)
      else coalesce(e.last_max, 0) + 1000 * o.n
    end
  from outside o, edges e
  where i.id = o.id;
end $$;

revoke execute on function update_trip from public, anon;
grant execute on function update_trip to authenticated;
