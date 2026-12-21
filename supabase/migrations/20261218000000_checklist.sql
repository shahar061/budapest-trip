-- The pre-trip checklist: things to do before leaving (kind 'task') and things to pack (kind 'pack').
--
-- due_days_before counts back from trips.start_date, so a task "a week before" moves with the trip
-- when its dates change; null means no deadline. assignee is the member who owns a task (null: any
-- of us). A per_person item is done separately by each member (packing, eSIM); any other item is
-- done once for everyone. auto 'stays' marks an item the app treats as done once the trip has a
-- hotel on the לינה tab.
--
-- A row of checklist_checks is one tick: for a shared item any member's tick means done, and anyone
-- can untick it; for a per_person item each member ticks their own.

create table checklist_items (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references trips (id) on delete cascade,
  kind text not null default 'task' check (kind in ('task', 'pack')),
  section text not null default 'other' check (
    section in ('documents', 'bookings', 'money', 'home', 'other', 'essentials', 'clothes', 'health', 'gear')
  ),
  title text not null check (length(title) between 1 and 200),
  note text check (length(note) <= 1000),
  due_days_before integer check (due_days_before between 0 and 365),
  assignee uuid references auth.users (id) on delete set null,
  per_person boolean not null default false,
  auto text check (auto in ('stays')),
  sort_order integer not null default 0,
  created_by uuid references auth.users (id) default auth.uid(),
  created_at timestamptz not null default now()
);
create index on checklist_items (trip_id, kind, section, sort_order);

create table checklist_checks (
  item_id uuid not null references checklist_items (id) on delete cascade,
  trip_id uuid not null references trips (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade default auth.uid(),
  checked_at timestamptz not null default now(),
  primary key (item_id, user_id)
);
create index on checklist_checks (trip_id);

alter table checklist_items enable row level security;
create policy "members all" on checklist_items for all using (is_trip_member(trip_id)) with check (is_trip_member(trip_id));

alter table checklist_checks enable row level security;
create policy "members read" on checklist_checks for select using (is_trip_member(trip_id));
-- A member ticks only as themselves, and only an item of the same trip.
create policy "members tick" on checklist_checks for insert with check (
  user_id = auth.uid()
  and is_trip_member(trip_id)
  and exists (select 1 from checklist_items i where i.id = item_id and i.trip_id = checklist_checks.trip_id)
);
create policy "members untick" on checklist_checks for delete using (is_trip_member(trip_id));

alter publication supabase_realtime add table checklist_items;
alter publication supabase_realtime add table checklist_checks;
