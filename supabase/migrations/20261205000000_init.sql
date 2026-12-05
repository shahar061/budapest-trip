-- Core schema for the trip planner.
-- Every row hangs off a trip; access is granted through trip_members (RLS).

create type place_category as enum ('food', 'baths', 'sight', 'market', 'shopping', 'nightlife', 'other');
create type place_source as enum ('manual', 'video', 'suggestion');
create type item_kind as enum ('place', 'flight', 'lodging', 'transport', 'note');
create type document_kind as enum ('flight', 'lodging', 'insurance', 'passport', 'ticket', 'other');
create type expense_category as enum ('food', 'attractions', 'transport', 'shopping', 'lodging', 'other');
create type currency_code as enum ('HUF', 'EUR', 'ILS');
create type video_status as enum ('queued', 'downloading', 'transcribing', 'extracting', 'ready', 'failed');
create type candidate_status as enum ('pending', 'accepted', 'rejected');

-- Trips and membership ------------------------------------------------------

create table trips (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  start_date date not null,
  end_date date not null check (end_date >= start_date),
  local_currency currency_code not null default 'HUF',
  home_currency currency_code not null default 'ILS',
  created_by uuid not null references auth.users (id),
  created_at timestamptz not null default now()
);

create table trip_members (
  trip_id uuid not null references trips (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now(),
  primary key (trip_id, user_id)
);
create index on trip_members (user_id);

-- An invite by email; turned into a membership when that email signs in.
create table trip_invites (
  trip_id uuid not null references trips (id) on delete cascade,
  email text not null check (email = lower(email)),
  invited_by uuid not null references auth.users (id),
  created_at timestamptz not null default now(),
  primary key (trip_id, email)
);

-- security definer so RLS policies can call it without recursing into trip_members' own policy.
create function is_trip_member(t uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.trip_members m where m.trip_id = t and m.user_id = auth.uid()
  );
$$;

-- Places (the pool) ---------------------------------------------------------

create table places (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references trips (id) on delete cascade,
  name text not null,
  category place_category not null default 'other',
  address text,
  lat double precision,
  lng double precision,
  google_place_id text,
  opening_hours jsonb,
  url text,
  notes text,
  source place_source not null default 'manual',
  source_video_id uuid,
  created_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  unique (trip_id, google_place_id)
);
create index on places (trip_id);

create table place_votes (
  place_id uuid not null references places (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (place_id, user_id)
);

-- Itinerary (schedule, timeline, map routes and PDF all read this) ---------

create table itinerary_items (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references trips (id) on delete cascade,
  day date not null,
  start_time time,
  duration_minutes integer check (duration_minutes > 0),
  sort_order double precision not null default 0,
  kind item_kind not null default 'place',
  place_id uuid references places (id) on delete set null,
  title text,
  notes text,
  details jsonb not null default '{}',
  created_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  check (place_id is not null or title is not null)
);
create index on itinerary_items (trip_id, day, sort_order);

-- Documents (files live in the private `documents` storage bucket) ---------

create table documents (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references trips (id) on delete cascade,
  kind document_kind not null default 'other',
  title text not null,
  storage_path text not null unique,
  mime_type text,
  size_bytes bigint,
  relevant_on date,
  itinerary_item_id uuid references itinerary_items (id) on delete set null,
  is_sensitive boolean not null default false,
  available_offline boolean not null default false,
  uploaded_by uuid references auth.users (id),
  created_at timestamptz not null default now()
);
create index on documents (trip_id, relevant_on);

-- Expenses ------------------------------------------------------------------

create table expenses (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references trips (id) on delete cascade,
  amount numeric(12, 2) not null check (amount > 0),
  currency currency_code not null,
  -- 1 unit of `currency` = rate_to_home units of the trip's home currency, fixed at entry time.
  rate_to_home numeric(14, 6) not null check (rate_to_home > 0),
  category expense_category not null default 'other',
  description text,
  paid_by uuid not null references auth.users (id),
  spent_on date not null default current_date,
  place_id uuid references places (id) on delete set null,
  created_at timestamptz not null default now()
);
create index on expenses (trip_id, spent_on);

-- Video imports -------------------------------------------------------------

create table video_imports (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references trips (id) on delete cascade,
  url text,
  platform text check (platform in ('tiktok', 'instagram', 'upload', 'other')),
  status video_status not null default 'queued',
  transcript text,
  language text,
  summary text,
  tips jsonb not null default '[]',
  error text,
  created_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index on video_imports (trip_id, created_at desc);

alter table places
  add constraint places_source_video_fk foreign key (source_video_id) references video_imports (id) on delete set null;

create table video_place_candidates (
  id uuid primary key default gen_random_uuid(),
  video_id uuid not null references video_imports (id) on delete cascade,
  trip_id uuid not null references trips (id) on delete cascade,
  name text not null,
  category place_category not null default 'other',
  quote text,
  google_place_id text,
  matched_name text,
  address text,
  lat double precision,
  lng double precision,
  status candidate_status not null default 'pending',
  place_id uuid references places (id) on delete set null,
  created_at timestamptz not null default now()
);
create index on video_place_candidates (video_id);

-- Row level security --------------------------------------------------------

alter table trips enable row level security;
alter table trip_members enable row level security;
alter table trip_invites enable row level security;
alter table places enable row level security;
alter table place_votes enable row level security;
alter table itinerary_items enable row level security;
alter table documents enable row level security;
alter table expenses enable row level security;
alter table video_imports enable row level security;
alter table video_place_candidates enable row level security;

create policy "members read trip" on trips for select using (is_trip_member(id));
create policy "members update trip" on trips for update using (is_trip_member(id));

create policy "members read members" on trip_members for select using (is_trip_member(trip_id));
create policy "members update own row" on trip_members for update using (user_id = auth.uid());

create policy "members manage invites" on trip_invites for all
  using (is_trip_member(trip_id)) with check (is_trip_member(trip_id) and invited_by = auth.uid());

-- Same rule for every trip-scoped table: members can do everything.
create policy "members all" on places for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));
create policy "members all" on itinerary_items for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));
create policy "members all" on documents for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));
create policy "members all" on expenses for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));
create policy "members all" on video_imports for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));
create policy "members all" on video_place_candidates for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));

create policy "members read votes" on place_votes for select
  using (exists (select 1 from places p where p.id = place_id and is_trip_member(p.trip_id)));
create policy "own votes" on place_votes for insert
  with check (user_id = auth.uid() and exists (select 1 from places p where p.id = place_id and is_trip_member(p.trip_id)));
create policy "remove own votes" on place_votes for delete using (user_id = auth.uid());

-- Trip creation and invites -------------------------------------------------

create function create_trip(p_name text, p_start date, p_end date)
returns uuid language plpgsql security definer set search_path = '' as $$
declare t uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  insert into public.trips (name, start_date, end_date, created_by)
    values (p_name, p_start, p_end, auth.uid()) returning id into t;
  insert into public.trip_members (trip_id, user_id) values (t, auth.uid());
  return t;
end $$;

-- Invites an email. If that person already has an account they join right away.
create function invite_to_trip(p_trip uuid, p_email text)
returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid;
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  select id into uid from auth.users where lower(email) = lower(p_email);
  if uid is not null then
    insert into public.trip_members (trip_id, user_id) values (p_trip, uid) on conflict do nothing;
  else
    insert into public.trip_invites (trip_id, email, invited_by)
      values (p_trip, lower(p_email), auth.uid()) on conflict do nothing;
  end if;
end $$;

create function accept_invites_on_signup() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.trip_members (trip_id, user_id)
    select trip_id, new.id from public.trip_invites where email = lower(new.email)
    on conflict do nothing;
  delete from public.trip_invites where email = lower(new.email);
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function accept_invites_on_signup();

revoke execute on function create_trip, invite_to_trip from anon;

-- Storage: private bucket, files stored under <trip_id>/<file> ---------------

insert into storage.buckets (id, name, public, file_size_limit)
  values ('documents', 'documents', false, 20971520);

create policy "members read documents" on storage.objects for select
  using (bucket_id = 'documents' and is_trip_member(((storage.foldername(name))[1])::uuid));
create policy "members upload documents" on storage.objects for insert
  with check (bucket_id = 'documents' and is_trip_member(((storage.foldername(name))[1])::uuid));
create policy "members delete documents" on storage.objects for delete
  using (bucket_id = 'documents' and is_trip_member(((storage.foldername(name))[1])::uuid));

-- Realtime: both phones see each other's edits live.
alter publication supabase_realtime add table places, place_votes, itinerary_items, expenses, video_imports, video_place_candidates;
