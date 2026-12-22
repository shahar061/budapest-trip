-- Managing who is on a trip: one organizer (trips.created_by) who can remove travelers, bring them
-- back, rename them and hand the role over. Everyone on the trip can still edit and invite.
--
-- Removing or leaving marks the membership (removed_at) instead of deleting it. That ends access at
-- once, because is_trip_member() skips marked rows and every policy, function and storage rule is
-- built on it. The row stays, so past expenses keep the person's name and a removal can be undone.

alter table trip_members
  add column removed_at timestamptz,
  -- Equal to user_id when they left by themselves.
  add column removed_by uuid references auth.users (id) on delete set null;

-- Same signature, so every policy that calls it picks up the change.
create or replace function is_trip_member(t uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1
    from public.trip_members m
    join public.trips tr on tr.id = m.trip_id
    where m.trip_id = t and m.user_id = auth.uid() and m.removed_at is null and tr.deleted_at is null
  );
$$;

-- Whether the signed-in user runs the trip.
create function is_trip_organizer(t uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select public.is_trip_member(t)
    and exists (select 1 from public.trips where id = t and created_by = auth.uid());
$$;

-- Closing two gaps --------------------------------------------------------------

-- "members update own row" let a traveler change any column of their row, so they could move it to
-- another trip or clear removed_at. Only the name is theirs to change.
revoke update on trip_members from anon, authenticated;
grant update (display_name) on trip_members to authenticated;

-- "members update trip" let any traveler make themselves the organizer, or delete the trip without
-- being its organizer. Only this schema's functions (which run as their owner) change these.
create function guard_trip_owner() returns trigger
language plpgsql set search_path = '' as $$
begin
  if current_user in ('anon', 'authenticated')
     and (new.id, new.created_by, new.created_at, new.deleted_at, new.deleted_by)
         is distinct from (old.id, old.created_by, old.created_at, old.deleted_at, old.deleted_by) then
    raise exception 'only the trip''s organizer can change this, through its own function';
  end if;
  return new;
end $$;

create trigger trips_guard_owner before update on trips
  for each row execute function guard_trip_owner();

-- Reading -----------------------------------------------------------------------

-- A removed person still sees their own row, so their phone hears about the removal live.
drop policy "members read members" on trip_members;
create policy "members read members" on trip_members for select
  using (user_id = auth.uid() or is_trip_member(trip_id));

-- Everyone who is or was on the trip, in the order they joined. The name falls back to the one on
-- their Google or Apple account.
create function trip_travelers(p_trip uuid)
returns table (
  user_id uuid, display_name text, account_name text, email text, is_organizer boolean,
  created_at timestamptz, removed_at timestamptz
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  return query
    select m.user_id, m.display_name,
           nullif(trim(coalesce(u.raw_user_meta_data ->> 'full_name', u.raw_user_meta_data ->> 'name', '')), ''),
           u.email::text, t.created_by = m.user_id, m.created_at, m.removed_at
    from public.trip_members m
    join public.trips t on t.id = m.trip_id
    join auth.users u on u.id = m.user_id
    where m.trip_id = p_trip
    order by m.created_at, m.user_id;
end $$;

-- Changing ----------------------------------------------------------------------

create function remove_traveler(p_trip uuid, p_user uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_trip_organizer(p_trip) then raise exception 'only the organizer can remove travelers'; end if;
  if p_user = auth.uid() then raise exception 'hand the trip over before leaving it'; end if;
  update public.trip_members set removed_at = now(), removed_by = auth.uid()
    where trip_id = p_trip and user_id = p_user and removed_at is null;
  if not found then raise exception 'not on this trip'; end if;
end $$;

create function restore_traveler(p_trip uuid, p_user uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_trip_organizer(p_trip) then raise exception 'only the organizer can bring travelers back'; end if;
  update public.trip_members set removed_at = null, removed_by = null
    where trip_id = p_trip and user_id = p_user and removed_at is not null;
  if not found then raise exception 'not a former traveler of this trip'; end if;
end $$;

-- The organizer renames anyone; everyone else only themselves. Blank goes back to the account's name.
create function rename_traveler(p_trip uuid, p_user uuid, p_name text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  if p_user <> auth.uid() and not public.is_trip_organizer(p_trip) then
    raise exception 'only the organizer can rename others';
  end if;
  update public.trip_members set display_name = nullif(left(trim(p_name), 40), '')
    where trip_id = p_trip and user_id = p_user;
  if not found then raise exception 'not on this trip'; end if;
end $$;

create function transfer_trip(p_trip uuid, p_user uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_trip_organizer(p_trip) then raise exception 'only the organizer can hand the trip over'; end if;
  if not exists (
    select 1 from public.trip_members where trip_id = p_trip and user_id = p_user and removed_at is null
  ) then raise exception 'not on this trip'; end if;
  update public.trips set created_by = p_user where id = p_trip;
  -- trips is not in the realtime publication; touching both rows tells open phones about it.
  update public.trip_members set removed_at = null
    where trip_id = p_trip and user_id in (p_user, auth.uid());
end $$;

create or replace function leave_trip(p_trip uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  if exists (select 1 from public.trips where id = p_trip and created_by = auth.uid()) then
    raise exception 'the trip''s creator deletes the trip instead of leaving it';
  end if;
  update public.trip_members set removed_at = now(), removed_by = auth.uid()
    where trip_id = p_trip and user_id = auth.uid();
end $$;

-- An invite also brings back someone who left. Someone the organizer removed comes back only when
-- the organizer invites them.
create or replace function invite_to_trip(p_trip uuid, p_email text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  uid uuid;
  mail text := lower(trim(p_email));
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  select id into uid from auth.users where lower(email) = mail;
  if uid is null then
    insert into public.trip_invites (trip_id, email, invited_by)
      values (p_trip, mail, auth.uid()) on conflict do nothing;
    return;
  end if;
  if exists (
    select 1 from public.trip_members
    where trip_id = p_trip and user_id = uid and removed_at is not null and removed_by is distinct from uid
  ) and not public.is_trip_organizer(p_trip) then
    raise exception 'removed by the organizer';
  end if;
  insert into public.trip_members (trip_id, user_id) values (p_trip, uid)
    on conflict (trip_id, user_id) do update set removed_at = null, removed_by = null;
end $$;

revoke execute on function
  is_trip_organizer, trip_travelers, remove_traveler, restore_traveler, rename_traveler, transfer_trip
  from public, anon;
grant execute on function
  is_trip_organizer, trip_travelers, remove_traveler, restore_traveler, rename_traveler, transfer_trip
  to authenticated;

-- Open phones hear about joins, removals and new names.
alter publication supabase_realtime add table trip_members;
