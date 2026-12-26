-- User types. Trial: everyone without a row here; the free import limits apply. Paid: bought the
-- yearly plan, until its end date. Free: unlimited without paying, picked by hand.
--
-- Like the import limits, all of this is for the service role and the SQL editor only.

create table user_plans (
  user_id uuid primary key references auth.users (id) on delete cascade,
  plan text not null check (plan in ('paid', 'free')),
  -- When the plan stops; null on a free one means it doesn't.
  ends_at timestamptz,
  created_at timestamptz not null default now(),
  check (plan = 'free' or ends_at is not null)
);
alter table user_plans enable row level security;

create function has_plan(p_user uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.user_plans p
    where p.user_id = p_user and (p.ends_at is null or p.ends_at > now())
  )
$$;

-- Picks someone's type by email, from the SQL editor:
--   select set_user_plan('someone@example.com', 'free');
--   select set_user_plan('someone@example.com', 'trial');
-- They need to have signed in once.
create function set_user_plan(p_email text, p_plan text, p_ends_at timestamptz default null)
returns void language plpgsql volatile security definer set search_path = '' as $$
declare
  v_user uuid;
begin
  select id into v_user from auth.users where lower(email) = lower(trim(p_email));
  if v_user is null then raise exception 'no account with the email %', p_email; end if;
  if p_plan = 'trial' then
    delete from public.user_plans where user_id = v_user;
  else
    insert into public.user_plans (user_id, plan, ends_at) values (v_user, p_plan, p_ends_at)
      on conflict (user_id) do update set plan = excluded.plan, ends_at = excluded.ends_at;
  end if;
end $$;

-- Same as before, except that a plan lifts the limits too: for everyone on the trips its owner
-- organizes, and for the owner on any trip.
create or replace function import_allowance(p_trip uuid, p_user uuid)
returns table (unlimited boolean, trip_used integer, trip_limit integer, person_used integer, person_limit integer)
language sql stable security definer set search_path = '' as $$
  select
    exists (select 1 from public.trip_unlocks u where u.trip_id = p_trip)
      or public.has_plan(p_user)
      or exists (select 1 from public.trips t where t.id = p_trip and public.has_plan(t.created_by)),
    (select count(*)::integer from public.import_uses u
      where u.trip_id = p_trip and (u.finished or u.created_at > now() - interval '10 minutes')),
    5,
    (select count(*)::integer from public.import_uses u
      where u.user_id = p_user and u.created_at > now() - interval '12 months'
        and (u.finished or u.created_at > now() - interval '10 minutes')),
    10
$$;

revoke all on table user_plans from anon, authenticated;
revoke all on function has_plan(uuid) from public, anon, authenticated;
revoke all on function set_user_plan(text, text, timestamptz) from public, anon, authenticated;
grant execute on function has_plan(uuid) to service_role;
grant execute on function set_user_plan(text, text, timestamptz) to service_role;
