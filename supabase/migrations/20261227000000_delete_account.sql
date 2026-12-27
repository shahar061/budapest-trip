-- Deleting an account.
--
-- The web app's /api/account/delete does it, with the service role: it calls
-- prepare_account_deletion(), removes the files and rows that go with the account, and deletes the
-- user. What the person added to trips that carry on (places, plan, stays, expenses) stays, without
-- anything that says who they were.
--
-- Expenses must still add up afterwards, so in each such trip the person is replaced by a random id
-- that belongs to nobody. trip_travelers() lists it as a deleted account, with no name or email.

-- Those ids are not users, so these two columns can't reference auth.users any more. The trigger
-- below does what the references did. Only this schema's functions write trip_members.user_id.
alter table trip_members drop constraint trip_members_user_id_fkey;
alter table expenses drop constraint expenses_paid_by_fkey;

-- A payer used to be any user; keep at least that they are, or were, on the trip.
create function check_expense_payer() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and (new.trip_id, new.paid_by) = (old.trip_id, old.paid_by) then return new; end if;
  if not exists (select 1 from public.trip_members where trip_id = new.trip_id and user_id = new.paid_by) then
    raise exception 'the payer is not on this trip' using errcode = '23503';
  end if;
  return new;
end $$;
create trigger expenses_check_payer before insert or update of paid_by, trip_id on expenses
  for each row execute function check_expense_payer();

-- The rest only record who did something, and must not block deleting an account. trips.created_by
-- still does: a trip needs an organizer, so it is handed over or deleted first.
alter table trips drop constraint trips_deleted_by_fkey,
  add constraint trips_deleted_by_fkey foreign key (deleted_by) references auth.users (id) on delete set null;
alter table trip_invites alter column invited_by drop not null,
  drop constraint trip_invites_invited_by_fkey,
  add constraint trip_invites_invited_by_fkey foreign key (invited_by) references auth.users (id) on delete set null;
alter table video_imports drop constraint video_imports_created_by_fkey,
  add constraint video_imports_created_by_fkey foreign key (created_by) references auth.users (id) on delete set null;
alter table checklist_items drop constraint checklist_items_created_by_fkey,
  add constraint checklist_items_created_by_fkey foreign key (created_by) references auth.users (id) on delete set null;
alter table stays drop constraint stays_created_by_fkey,
  add constraint stays_created_by_fkey foreign key (created_by) references auth.users (id) on delete set null;

-- Runs with the deletion itself, so it is all or nothing, also when a user is deleted from the
-- Supabase dashboard.
create function forget_user() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  t uuid;
  nobody uuid;
begin
  for t in
    select trip_id from public.trip_members where user_id = old.id
    union select trip_id from public.expenses where paid_by = old.id
  loop
    nobody := gen_random_uuid();
    update public.trip_members
      set user_id = nobody, display_name = null, removed_at = coalesce(removed_at, now()),
          removed_by = null
      where trip_id = t and user_id = old.id;
    -- They paid for something on a trip they left before leaving kept their row.
    if not found then
      insert into public.trip_members (trip_id, user_id, removed_at) values (t, nobody, now());
    end if;
    update public.expenses set paid_by = nobody where trip_id = t and paid_by = old.id;
  end loop;
  -- Pasted text can be a private message. The places found in it stay.
  update public.video_imports set transcript = null where created_by = old.id and url is null;
  return old;
end $$;
create trigger on_auth_user_deleted before delete on auth.users
  for each row execute function forget_user();

-- What the delete screen shows: the shared trips the signed-in user organizes, each with who can
-- take it over (in the order they joined), and how much is deleted with the account.
create function account_deletion_preview() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  return jsonb_build_object(
    'shared', coalesce((
      select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name, 'members', m.list) order by t.start_date desc, t.id)
      from public.trips t
      cross join lateral (
        select jsonb_agg(jsonb_build_object('user_id', tm.user_id, 'name', coalesce(
                 nullif(trim(tm.display_name), ''),
                 nullif(trim(coalesce(u.raw_user_meta_data ->> 'full_name', u.raw_user_meta_data ->> 'name', '')), ''),
                 split_part(u.email, '@', 1)
               )) order by tm.created_at, tm.user_id) as list
        from public.trip_members tm join auth.users u on u.id = tm.user_id
        where tm.trip_id = t.id and tm.removed_at is null and tm.user_id <> auth.uid()
      ) m
      where t.created_by = auth.uid() and t.deleted_at is null and m.list is not null
    ), '[]'::jsonb),
    'own_trips', (
      select count(*) from public.trips t
      where t.created_by = auth.uid() and (t.deleted_at is not null or not exists (
        select 1 from public.trip_members tm
        where tm.trip_id = t.id and tm.removed_at is null and tm.user_id <> auth.uid()
      ))
    ),
    'documents', (select count(*) from public.documents d where d.uploaded_by = auth.uid())
  );
end $$;

-- Settles every trip the user organizes, in one step. p_choices maps the id of each shared trip to
-- its new organizer, or to null to delete it for everyone. A trip that isn't shared needs no choice:
-- it is deleted. Raises 'choices_outdated' when the choices don't match the trips any more (someone
-- joined or left meanwhile), and changes nothing. Trips to delete are hidden from everyone at once;
-- the caller then removes their files and rows. Calling it again after a failure is safe.
create function prepare_account_deletion(p_user uuid, p_choices jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare
  t record;
  heir uuid;
begin
  -- Locked in a fixed order, so nobody joins or leaves one of these trips half way.
  for t in select id from public.trips where created_by = p_user and deleted_at is null order by id for update loop
    perform 1 from public.trip_members where trip_id = t.id for update;
    if exists (
      select 1 from public.trip_members where trip_id = t.id and removed_at is null and user_id <> p_user
    ) then
      if not coalesce(p_choices, '{}'::jsonb) ? t.id::text then
        raise exception 'choices_outdated';
      end if;
      heir := (p_choices ->> t.id::text)::uuid;
      if heir is not null then
        if heir = p_user or not exists (
          select 1 from public.trip_members where trip_id = t.id and user_id = heir and removed_at is null
        ) then
          raise exception 'choices_outdated';
        end if;
        update public.trips set created_by = heir where id = t.id;
        -- trips is not in the realtime publication; touching the row tells open phones about it.
        update public.trip_members set removed_at = null where trip_id = t.id and user_id = heir;
        continue;
      end if;
    end if;
    update public.trips set deleted_at = now(), deleted_by = p_user where id = t.id;
  end loop;
end $$;

-- The files the user uploaded, wherever they are: their documents, and videos still being read.
create function account_storage_files(p_user uuid)
returns table (bucket_id text, name text)
language sql stable security definer set search_path = '' as $$
  select o.bucket_id, o.name from storage.objects o
  where o.bucket_id in ('documents', 'videos')
    and (o.owner_id = p_user::text
      or (o.bucket_id = 'documents' and o.name in (select storage_path from public.documents where uploaded_by = p_user))
      or (o.bucket_id = 'videos' and o.name in (select storage_path from public.video_imports where created_by = p_user)));
$$;

revoke execute on function account_deletion_preview from public, anon;
grant execute on function account_deletion_preview to authenticated;
revoke execute on function prepare_account_deletion, account_storage_files from public, anon, authenticated;
grant execute on function prepare_account_deletion, account_storage_files to service_role;

-- Same as before, plus whether the account behind a former traveler was deleted.
drop function trip_travelers(uuid);
create function trip_travelers(p_trip uuid)
returns table (
  user_id uuid, display_name text, account_name text, email text, is_organizer boolean,
  created_at timestamptz, removed_at timestamptz, account_deleted boolean
)
language plpgsql stable security definer set search_path = '' as $$
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  return query
    select m.user_id, m.display_name,
           nullif(trim(coalesce(u.raw_user_meta_data ->> 'full_name', u.raw_user_meta_data ->> 'name', '')), ''),
           u.email::text, t.created_by = m.user_id, m.created_at, m.removed_at, u.id is null
    from public.trip_members m
    join public.trips t on t.id = m.trip_id
    left join auth.users u on u.id = m.user_id
    where m.trip_id = p_trip
    order by m.created_at, m.user_id;
end $$;
revoke execute on function trip_travelers from public, anon;
grant execute on function trip_travelers to authenticated;

-- Same as before, except that a deleted account can't be brought back or renamed.
create or replace function restore_traveler(p_trip uuid, p_user uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_trip_organizer(p_trip) then raise exception 'only the organizer can bring travelers back'; end if;
  update public.trip_members set removed_at = null, removed_by = null
    where trip_id = p_trip and user_id = p_user and removed_at is not null
      and exists (select 1 from auth.users where id = p_user);
  if not found then raise exception 'not a former traveler of this trip'; end if;
end $$;

create or replace function rename_traveler(p_trip uuid, p_user uuid, p_name text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  if p_user <> auth.uid() and not public.is_trip_organizer(p_trip) then
    raise exception 'only the organizer can rename others';
  end if;
  update public.trip_members set display_name = nullif(left(trim(p_name), 40), '')
    where trip_id = p_trip and user_id = p_user
      and exists (select 1 from auth.users where id = p_user);
  if not found then raise exception 'not on this trip'; end if;
end $$;
