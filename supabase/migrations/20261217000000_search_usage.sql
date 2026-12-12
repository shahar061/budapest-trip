-- Hotel search goes to HERE's Discover API too, so it gets its own counter in route_usage:
-- 'search', capped at 5,000 a month (HERE's free base plan includes about 30,000 searches a month;
-- hotels are entered a few at a time, so this leaves plenty of room). Same claim function.

alter table route_usage drop constraint route_usage_service_check;
alter table route_usage add constraint route_usage_service_check check (service in ('transit', 'routing', 'search'));

create or replace function claim_route_call(p_service text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  cap integer := case p_service when 'transit' then 4500 when 'routing' then 27000 when 'search' then 5000 else 0 end;
  used integer;
begin
  if auth.uid() is null or cap = 0 then return false; end if;
  insert into public.route_usage as u (month, service, calls)
  values (date_trunc('month', now() at time zone 'utc')::date, p_service, 1)
  on conflict (month, service) do update set calls = u.calls + 1 where u.calls < cap
  returning calls into used;
  return used is not null;
end $$;

create or replace function route_usage_this_month()
returns table (service text, calls integer, cap integer) language sql stable security definer set search_path = '' as $$
  select s.service, coalesce(u.calls, 0), s.cap
  from (values ('transit', 4500), ('routing', 27000), ('search', 5000)) as s (service, cap)
  left join public.route_usage u
    on u.service = s.service and u.month = date_trunc('month', now() at time zone 'utc')::date
$$;
