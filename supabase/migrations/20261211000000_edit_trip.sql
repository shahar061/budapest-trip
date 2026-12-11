-- Editing a trip after setup.
--
-- update_trip saves the setup fields and keeps the day plan in step with new dates, in one
-- transaction. It runs as the caller, so RLS ("members update trip", "members all" on
-- itinerary_items) and the trips_check_settings trigger still apply.
--
-- p_shift_days moves every itinerary item by that many days (the trip moved, the plan moves
-- with it). After that, items that fall outside the new dates are not dropped: those before
-- the first day go to the top of the first day, those after the last day to the bottom of the
-- last day, in their old order, so nothing disappears from the schedule.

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
  p_shift_days integer default 0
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
    home_currency = upper(p_home_currency)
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
