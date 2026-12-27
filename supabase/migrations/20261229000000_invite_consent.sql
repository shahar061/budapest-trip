-- Joining a trip is the invited person's choice, and anyone can report content or block a person.
--
-- Invitations: invite_to_trip() no longer adds anyone. Every invitation waits in trip_invites until
-- the person with that (confirmed) email accepts or declines it, also when they already have an
-- account, were on the trip before, or signed up after being invited.
--
-- Blocking: stops invitations between two people, both ways and without telling the other one. An
-- invitation sent to someone who blocked its sender looks like one that wasn't answered yet.
--
-- Reports: saved with a copy of what was reported, for the developer to read (service role only).

-- Invitations -------------------------------------------------------------------

alter table trip_invites add column declined_at timestamptz;
create index on trip_invites (email);

-- Members read and cancel invitations; only invite_to_trip() writes them, so its rules can't be skipped.
drop policy "members manage invites" on trip_invites;
create policy "members read invites" on trip_invites for select using (is_trip_member(trip_id));
create policy "members cancel invites" on trip_invites for delete using (is_trip_member(trip_id));

-- Signing up no longer joins the trips that were waiting: the app shows them as invitations.
drop trigger on_auth_user_created on auth.users;
drop function accept_invites_on_signup();

-- Blocks ------------------------------------------------------------------------

create table user_blocks (
  blocker uuid not null references auth.users (id) on delete cascade default auth.uid(),
  blocked uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker, blocked),
  check (blocker <> blocked)
);
create index on user_blocks (blocked);
alter table user_blocks enable row level security;
-- Written by block_user(). The blocked person can't see that they are blocked.
create policy "own blocks" on user_blocks for select using (blocker = auth.uid());
create policy "unblock" on user_blocks for delete using (blocker = auth.uid());

-- Helpers, for the functions below only -------------------------------------------

-- The signed-in user's email, once they proved it is theirs.
create function my_confirmed_email() returns text
language sql stable security definer set search_path = '' as $$
  select lower(email) from auth.users where id = auth.uid() and email_confirmed_at is not null;
$$;

create function are_blocked(a uuid, b uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.user_blocks
    where (blocker = a and blocked = b) or (blocker = b and blocked = a)
  );
$$;

-- What to call someone: their name on the trip, else on their account, else the start of the email.
create function person_name(p_user uuid, p_trip uuid default null) returns text
language sql stable security definer set search_path = '' as $$
  select coalesce(
    (select nullif(trim(m.display_name), '') from public.trip_members m where m.trip_id = p_trip and m.user_id = p_user),
    nullif(trim(coalesce(u.raw_user_meta_data ->> 'full_name', u.raw_user_meta_data ->> 'name', '')), ''),
    split_part(u.email, '@', 1)
  ) from auth.users u where u.id = p_user;
$$;

-- Inviting ------------------------------------------------------------------------

-- Invites an email; inviting again asks again someone who declined. Someone the organizer removed
-- is invited only by the organizer.
create or replace function invite_to_trip(p_trip uuid, p_email text)
returns void language plpgsql security definer set search_path = '' as $$
declare
  uid uuid;
  mail text := lower(trim(p_email));
begin
  if not public.is_trip_member(p_trip) then raise exception 'not a member'; end if;
  select id into uid from auth.users where lower(email) = mail;
  if uid is not null then
    if exists (select 1 from public.trip_members where trip_id = p_trip and user_id = uid and removed_at is null) then
      return;
    end if;
    if exists (select 1 from public.user_blocks where blocker = auth.uid() and blocked = uid) then
      raise exception 'blocked by you';
    end if;
    if exists (
      select 1 from public.trip_members
      where trip_id = p_trip and user_id = uid and removed_at is not null and removed_by is distinct from uid
    ) and not public.is_trip_organizer(p_trip) then
      raise exception 'removed by the organizer';
    end if;
  end if;
  insert into public.trip_invites (trip_id, email, invited_by) values (p_trip, mail, auth.uid())
    on conflict (trip_id, email) do update
      set invited_by = excluded.invited_by, declined_at = null, created_at = now();
end $$;

-- Undoing a removal brings the person straight back. Later than that, or when they left by
-- themselves or there is a block, they get an invitation like everyone else.
create or replace function restore_traveler(p_trip uuid, p_user uuid)
returns void language plpgsql security definer set search_path = '' as $$
declare
  m record;
  mail text;
begin
  if not public.is_trip_organizer(p_trip) then raise exception 'only the organizer can bring travelers back'; end if;
  select removed_at, removed_by into m from public.trip_members
    where trip_id = p_trip and user_id = p_user and removed_at is not null for update;
  select email into mail from auth.users where id = p_user;
  if m.removed_at is null or mail is null then raise exception 'not a former traveler of this trip'; end if;
  if m.removed_by = auth.uid() and m.removed_at > now() - interval '10 minutes'
     and not public.are_blocked(auth.uid(), p_user) then
    update public.trip_members set removed_at = null, removed_by = null
      where trip_id = p_trip and user_id = p_user;
  else
    perform public.invite_to_trip(p_trip, mail);
  end if;
end $$;

-- Answering -----------------------------------------------------------------------

-- The invitations waiting for the signed-in user. This is all they see of a trip before joining.
-- blocked_on_trip: someone they blocked is on it, and would see their name and email.
create function my_invites()
returns table (
  trip_id uuid, trip_name text, start_date date, end_date date, travelers int,
  inviter_id uuid, inviter_name text, inviter_email text, blocked_on_trip boolean
)
language sql stable security definer set search_path = '' as $$
  select t.id, t.name, t.start_date, t.end_date,
         (select count(*)::int from public.trip_members m where m.trip_id = t.id and m.removed_at is null),
         i.invited_by, public.person_name(i.invited_by, t.id), u.email::text,
         exists (
           select 1 from public.trip_members m
           join public.user_blocks b on b.blocked = m.user_id and b.blocker = auth.uid()
           where m.trip_id = t.id and m.removed_at is null
         )
  from public.trip_invites i
  join public.trips t on t.id = i.trip_id and t.deleted_at is null
  left join auth.users u on u.id = i.invited_by
  where i.email = public.my_confirmed_email() and i.declined_at is null
    and (i.invited_by is null or not public.are_blocked(auth.uid(), i.invited_by))
    and not exists (
      select 1 from public.trip_members m
      where m.trip_id = t.id and m.user_id = auth.uid() and m.removed_at is null
    )
  order by i.created_at desc, t.id;
$$;

create function accept_invite(p_trip uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.my_invites() i where i.trip_id = p_trip) then
    raise exception 'no such invitation';
  end if;
  insert into public.trip_members (trip_id, user_id) values (p_trip, auth.uid())
    on conflict (trip_id, user_id) do update set removed_at = null, removed_by = null;
  delete from public.trip_invites where trip_id = p_trip and email = public.my_confirmed_email();
end $$;

-- Declines, or with p_undo takes that back.
create function decline_invite(p_trip uuid, p_undo boolean default false)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update public.trip_invites set declined_at = case when p_undo then null else now() end
    where trip_id = p_trip and email = public.my_confirmed_email();
  if not found then raise exception 'no such invitation'; end if;
end $$;

-- Blocking -----------------------------------------------------------------------

-- The trips the signed-in user and p_user are both on, and who runs each.
create function shared_trips(p_user uuid)
returns table (trip_id uuid, name text, organizer_id uuid, organizer_name text)
language sql stable security definer set search_path = '' as $$
  select t.id, t.name, t.created_by, public.person_name(t.created_by, t.id)
  from public.trips t
  where t.deleted_at is null
    and exists (select 1 from public.trip_members m where m.trip_id = t.id and m.user_id = auth.uid() and m.removed_at is null)
    and exists (select 1 from public.trip_members m where m.trip_id = t.id and m.user_id = p_user and m.removed_at is null)
  order by t.start_date desc, t.id;
$$;

-- Blocks p_user and, in the same step, takes them off the trips in p_remove (ones the caller runs)
-- and the caller off the trips in p_leave.
create function block_user(p_user uuid, p_remove uuid[] default '{}', p_leave uuid[] default '{}')
returns void language plpgsql security definer set search_path = '' as $$
declare t uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  insert into public.user_blocks (blocker, blocked) values (auth.uid(), p_user) on conflict do nothing;
  delete from public.trip_invites i using auth.users u
    where u.id = p_user and i.email = lower(u.email) and i.invited_by = auth.uid();
  foreach t in array p_remove loop perform public.remove_traveler(t, p_user); end loop;
  foreach t in array p_leave loop perform public.leave_trip(t); end loop;
end $$;

create function blocked_people()
returns table (user_id uuid, name text, created_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select b.blocked, public.person_name(b.blocked), b.created_at
  from public.user_blocks b where b.blocker = auth.uid() order by b.created_at desc;
$$;

-- Reports -------------------------------------------------------------------------

create table content_reports (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  -- Reports outlive the accounts and trips they are about, until they are handled.
  reporter uuid references auth.users (id) on delete set null,
  reported_user uuid references auth.users (id) on delete set null,
  trip_id uuid references trips (id) on delete set null,
  kind text not null check (kind in ('person', 'invite', 'place', 'plan', 'document', 'stay', 'expense', 'checklist')),
  item_id uuid,
  reason text not null check (reason in ('spam', 'harassment', 'offensive', 'impersonation', 'other')),
  details text check (length(details) <= 1000),
  -- What was reported, as it was then, so editing or deleting it doesn't hide it.
  content jsonb,
  handled_at timestamptz
);
create index on content_reports (reporter, created_at);
-- No policies: only the service role reads it.
alter table content_reports enable row level security;
revoke all on content_reports from anon, authenticated;

-- p_item: the reported row's id; for a person, their user id; for an invitation, null.
create function report_content(p_trip uuid, p_kind text, p_item uuid, p_reason text, p_details text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare
  who uuid;
  what jsonb;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if (select count(*) from public.content_reports where reporter = auth.uid() and created_at > now() - interval '1 day') >= 30 then
    raise exception 'too many reports';
  end if;

  if p_kind = 'invite' then
    select i.inviter_id, to_jsonb(i) into who, what from public.my_invites() i where i.trip_id = p_trip;
  elsif not public.is_trip_member(p_trip) then
    raise exception 'not a member';
  elsif p_kind = 'person' then
    select m.user_id, jsonb_build_object('name', public.person_name(m.user_id, p_trip), 'email', u.email) into who, what
      from public.trip_members m join auth.users u on u.id = m.user_id where m.trip_id = p_trip and m.user_id = p_item;
  elsif p_kind = 'place' then
    select x.created_by, to_jsonb(x) into who, what from public.places x where x.id = p_item and x.trip_id = p_trip;
  elsif p_kind = 'plan' then
    select x.created_by, to_jsonb(x) into who, what from public.itinerary_items x where x.id = p_item and x.trip_id = p_trip;
  elsif p_kind = 'document' then
    select x.uploaded_by, to_jsonb(x) into who, what from public.documents x where x.id = p_item and x.trip_id = p_trip;
  elsif p_kind = 'stay' then
    select x.created_by, to_jsonb(x) into who, what from public.stays x where x.id = p_item and x.trip_id = p_trip;
  elsif p_kind = 'expense' then
    select x.paid_by, to_jsonb(x) into who, what from public.expenses x where x.id = p_item and x.trip_id = p_trip;
  elsif p_kind = 'checklist' then
    select x.created_by, to_jsonb(x) into who, what from public.checklist_items x where x.id = p_item and x.trip_id = p_trip;
  end if;
  if what is null then raise exception 'nothing to report'; end if;

  insert into public.content_reports (reporter, reported_user, trip_id, kind, item_id, reason, details, content)
    values (
      auth.uid(),
      -- A deleted account leaves an id that belongs to nobody.
      (select id from auth.users where id = who),
      p_trip, p_kind, p_item, p_reason, nullif(left(trim(p_details), 1000), ''), what
    );
end $$;

-- Terms of use ----------------------------------------------------------------------

-- Which version of the terms the person agreed to, and when. The app asks again after a new one.
alter table user_settings
  add column terms_version text,
  add column terms_accepted_at timestamptz;

-- Deleting an account ----------------------------------------------------------------

-- Invitations to the deleted account's email, answered or not, go with it.
create function forget_invites() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.trip_invites where email = lower(old.email);
  return old;
end $$;
create trigger on_auth_user_deleted_invites before delete on auth.users
  for each row execute function forget_invites();

revoke execute on function my_confirmed_email, are_blocked, person_name, forget_invites
  from public, anon, authenticated;
revoke execute on function
  my_invites, accept_invite, decline_invite, shared_trips, block_user, blocked_people, report_content
  from public, anon;
grant execute on function
  my_invites, accept_invite, decline_invite, shared_trips, block_user, blocked_people, report_content
  to authenticated;
