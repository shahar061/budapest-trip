-- Keeps HERE inside its free tier.
--
-- Every call the app makes to HERE is counted per calendar month (UTC) and per HERE service:
-- 'transit' (Public Transit API, 5,000 free a month) and 'routing' (walk/car Routing API, 30,000
-- free a month). claim_route_call() adds one only while the month's count is under the cap, set at
-- 90% of the free amount, and the API route calls HERE only when it returns true. Cached legs
-- (route_legs) are not counted, since they don't reach HERE.

create table route_usage (
  month date not null,
  service text not null check (service in ('transit', 'routing')),
  calls integer not null default 0,
  primary key (month, service)
);

-- No policies: rows are only touched through the functions below.
alter table route_usage enable row level security;

create function claim_route_call(p_service text)
returns boolean language plpgsql security definer set search_path = '' as $$
declare
  cap integer := case p_service when 'transit' then 4500 when 'routing' then 27000 else 0 end;
  used integer;
begin
  if auth.uid() is null or cap = 0 then return false; end if;
  insert into public.route_usage as u (month, service, calls)
  values (date_trunc('month', now() at time zone 'utc')::date, p_service, 1)
  on conflict (month, service) do update set calls = u.calls + 1 where u.calls < cap
  returning calls into used;
  return used is not null;
end $$;

-- This month's counts and caps, for showing how much is left.
create function route_usage_this_month()
returns table (service text, calls integer, cap integer) language sql stable security definer set search_path = '' as $$
  select s.service, coalesce(u.calls, 0), s.cap
  from (values ('transit', 4500), ('routing', 27000)) as s (service, cap)
  left join public.route_usage u
    on u.service = s.service and u.month = date_trunc('month', now() at time zone 'utc')::date
$$;

revoke all on function claim_route_call(text) from public, anon;
revoke all on function route_usage_this_month() from public, anon;
grant execute on function claim_route_call(text) to authenticated;
grant execute on function route_usage_this_month() to authenticated;
