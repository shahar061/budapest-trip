-- A monthly spending cap for all imports together, and a switch for the video downloader.
--
-- Imports are open to everyone, so the per-trip and per-person limits no longer bound the total.
-- Every run, on unlimited trips and failed ones too, sets aside an estimate when it starts and
-- replaces it with what the paid services charged when it ends. A run that dies without reporting
-- keeps its estimate. Months are UTC, like route_usage.
--
-- As before, all of this is for the service role and the SQL editor only.

-- One row, changed from the SQL editor and read by the next import, with no deploy:
--   update import_settings set monthly_cap_usd = 40 where id;
--   update import_settings set video_download = false where id;
create table import_settings (
  id boolean primary key default true check (id),
  -- 0 stops all imports.
  monthly_cap_usd numeric(10, 2) not null default 25 check (monthly_cap_usd >= 0),
  -- Off: TikTok and Instagram links are read from the post's caption, and no video is fetched.
  video_download boolean not null default true
);
alter table import_settings enable row level security;
insert into import_settings default values;

-- One row per run. Not tied to a trip or a person: only the total matters here.
create table import_costs (
  id uuid primary key default gen_random_uuid(),
  usd numeric(10, 6) not null check (usd >= 0),
  settled boolean not null default false,
  created_at timestamptz not null default now()
);
create index on import_costs (created_at);
alter table import_costs enable row level security;

create function import_spend_this_month() returns numeric
language sql stable security definer set search_path = '' as $$
  select coalesce(sum(c.usd), 0) from public.import_costs c
  where c.created_at >= date_trunc('month', now() at time zone 'utc') at time zone 'utc'
$$;

-- Same as before, plus the cap: `refused` is 'app' when the month's money is used up, on unlimited
-- trips too. `cost_id` is the run's row in import_costs, for settle_import_cost(), and
-- `video_download` is the switch as it stood when the run started.
drop function claim_import(uuid, uuid);
create function claim_import(p_trip uuid, p_user uuid)
returns table (use_id uuid, refused text, cost_id uuid, video_download boolean)
language plpgsql volatile security definer set search_path = '' as $$
declare
  -- What a run sets aside until its real cost is known. Most cost about a cent.
  estimate constant numeric := 0.05;
  a record;
  s record;
  v_use uuid;
  v_cost uuid;
begin
  -- Two imports started at once must not both take the last one. Always the trip, then the
  -- person, then the whole app, so claims can't wait for each other.
  perform pg_advisory_xact_lock(hashtextextended('import-trip:' || p_trip, 0));
  perform pg_advisory_xact_lock(hashtextextended('import-person:' || p_user, 0));

  select * into a from public.import_allowance(p_trip, p_user);
  if not a.unlimited and a.trip_used >= a.trip_limit then
    return query select null::uuid, 'trip'::text, null::uuid, null::boolean;
    return;
  elsif not a.unlimited and a.person_used >= a.person_limit then
    return query select null::uuid, 'person'::text, null::uuid, null::boolean;
    return;
  end if;

  perform pg_advisory_xact_lock(hashtextextended('import-spend', 0));
  select * into strict s from public.import_settings;
  if public.import_spend_this_month() + estimate > s.monthly_cap_usd then
    return query select null::uuid, 'app'::text, null::uuid, null::boolean;
    return;
  end if;

  insert into public.import_costs (usd) values (estimate) returning id into v_cost;
  if not a.unlimited then
    insert into public.import_uses (trip_id, user_id) values (p_trip, p_user) returning id into v_use;
  end if;
  return query select v_use, null::text, v_cost, s.video_download;
end $$;

-- Replaces a run's estimate with what it cost.
create function settle_import_cost(p_cost uuid, p_usd numeric)
returns void language sql volatile security definer set search_path = '' as $$
  update public.import_costs set usd = p_usd, settled = true where id = p_cost
$$;

revoke all on table import_settings, import_costs from anon, authenticated;
revoke all on function import_spend_this_month() from public, anon, authenticated;
revoke all on function claim_import(uuid, uuid) from public, anon, authenticated;
revoke all on function settle_import_cost(uuid, numeric) from public, anon, authenticated;
grant execute on function import_spend_this_month() to service_role;
grant execute on function claim_import(uuid, uuid) to service_role;
grant execute on function settle_import_cost(uuid, numeric) to service_role;
