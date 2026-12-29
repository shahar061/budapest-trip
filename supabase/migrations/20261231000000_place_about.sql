-- A sentence or two about each place in the pool, written by the outside AI that also reads imports.
--
-- One row per place and language, because people on one trip can use the app in different languages.
-- Rows are written by the server only (POST /api/trips/[tripId]/places/about).

create table place_about (
  place_id uuid not null references places (id) on delete cascade,
  trip_id uuid not null references trips (id) on delete cascade,
  locale text not null,
  -- Null: the AI was asked and doesn't know the place, so it isn't asked again.
  about text,
  created_at timestamptz not null default now(),
  primary key (place_id, locale)
);
create index on place_about (trip_id);
alter table place_about enable row level security;
create policy "members read" on place_about for select using (is_trip_member(trip_id));
revoke all on table place_about from anon, authenticated;
grant select on table place_about to authenticated;

-- A place that was renamed, or is now somewhere else, needs a new text.
create function forget_place_about() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.place_about where place_id = new.id;
  return null;
end $$;
create trigger places_forget_about after update on places
  for each row when (
    old.name is distinct from new.name
    or old.address is distinct from new.address
    or old.category is distinct from new.category
  ) execute function forget_place_about();
revoke all on function forget_place_about() from public, anon, authenticated;

-- Its own permission: the one for imports (ai_import_allowed_at) said that only imports are sent.
-- Null: never given, or taken back. As there, another service receiving this means asking again.
alter table user_settings add column ai_places_allowed_at timestamptz;

-- One call describes up to 20 places. Counted per person by claim_map_call(), like searches.
insert into map_limits (service, app_month, person_day, person_month) values ('describe', 5000, 30, 100);

-- Sets money aside for one AI call that isn't an import, under the same monthly cap. Null when the
-- month's money is used up. Settled with settle_import_cost().
create function claim_ai_cost(p_estimate numeric) returns uuid
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_cost uuid;
begin
  perform pg_advisory_xact_lock(hashtextextended('import-spend', 0));
  if public.import_spend_this_month() + p_estimate > (select monthly_cap_usd from public.import_settings) then
    return null;
  end if;
  insert into public.import_costs (usd) values (p_estimate) returning id into v_cost;
  return v_cost;
end $$;
revoke all on function claim_ai_cost(numeric) from public, anon, authenticated;
grant execute on function claim_ai_cost(numeric) to service_role;
