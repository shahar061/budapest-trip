-- A filter for offensive trip and traveler names, which strangers see in an invitation before they
-- join, and what the alert about new reports needs.

-- Words and phrases a name can't contain: hate, sexual insults and calls for violence, in lower
-- case, with single spaces. Whole words only, so real places and people's names pass. Leave out
-- words that are also names or places (Kike, Porn, Cock) or that fit a trip (Nazi, for museums).
-- Add a word: insert into blocked_name_words values ('...');
create table blocked_name_words (word text primary key check (word = lower(trim(word)) and word <> ''));
alter table blocked_name_words enable row level security;
revoke all on blocked_name_words from anon, authenticated;

insert into blocked_name_words (word) values
  ('fuck'), ('fucks'), ('fucked'), ('fucker'), ('fuckers'), ('fucking'), ('motherfucker'), ('motherfuckers'),
  ('cunt'), ('cunts'), ('whore'), ('whores'), ('slut'), ('sluts'), ('bitch'), ('bitches'),
  ('nigger'), ('niggers'), ('nigga'), ('niggas'), ('faggot'), ('faggots'), ('kikes'), ('wetback'), ('wetbacks'),
  ('tranny'), ('trannies'), ('rape'), ('rapist'), ('rapists'), ('porno'), ('pornhub'), ('child porn'),
  ('kill yourself'), ('heil hitler'), ('gas the jews'), ('death to jews'), ('death to arabs'),
  ('שרמוטה'), ('שרמוטות'), ('זונה'), ('זונות'), ('מזדיין'), ('מזדיינת'), ('מזדיינים'), ('להזדיין'), ('תזדיין'),
  ('תזדייני'), ('זיונים'), ('כוסאמק'), ('כוסעמק'), ('כוס אמק'), ('כוס אמא שלך'), ('קוקסינל'), ('כושי'), ('כושים'),
  ('פורנו'), ('מוות לערבים'), ('מוות ליהודים');

-- Whether a name may be shown. Sees through capitals, punctuation, Hebrew vowel marks, invisible
-- characters, stretched letters ("fuuuck") and digits for letters ("sh1t"). In Hebrew, the word may
-- start with ה, ו or ש; other prefixes make real words ("מזונות").
create function name_allowed(p_name text) returns boolean
language sql stable security definer set search_path = '' as $$
  with base as (
    select regexp_replace(
      regexp_replace(lower(normalize(coalesce(p_name, ''), NFKC)), '[\u0591-\u05C7\u200B-\u200F\u202A-\u202E\u2060\uFEFF]', '', 'g'),
      '(.)\1{2,}', '\1', 'g') as t
  ), spaced as (
    select ' ' || regexp_replace(v, '[\s.,;:!?"''()\[\]{}<>/\\|_*+=~`^&#%־–—-]+', ' ', 'g') || ' ' as t
    from base, unnest(array[t, translate(t, '013457@$', 'oieastas')]) v
  )
  select not exists (
    select 1 from spaced s join public.blocked_name_words w
      on s.t like '% ' || w.word || ' %' or (w.word ~ '^[א-ת]' and s.t ~ (' [הוש]{1,2}' || w.word || ' '))
  );
$$;

-- Checked when a name is set, so trips named before this stay editable.
create function check_trip_name() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and new.name is not distinct from old.name then return new; end if;
  if not public.name_allowed(new.name) then raise exception 'name not allowed'; end if;
  return new;
end $$;
create trigger trips_check_name before insert or update of name on trips
  for each row execute function check_trip_name();

create function check_traveler_name() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and new.display_name is not distinct from old.display_name then return new; end if;
  if not public.name_allowed(new.display_name) then raise exception 'name not allowed'; end if;
  return new;
end $$;
create trigger trip_members_check_name before insert or update of display_name on trip_members
  for each row execute function check_traveler_name();

-- As before, but an offensive name on the inviter's Google or Apple account, which can't be
-- refused, is left out: the invitation then shows their email.
create or replace function my_invites()
returns table (
  trip_id uuid, trip_name text, start_date date, end_date date, travelers int,
  inviter_id uuid, inviter_name text, inviter_email text, blocked_on_trip boolean
)
language sql stable security definer set search_path = '' as $$
  select t.id, t.name, t.start_date, t.end_date,
         (select count(*)::int from public.trip_members m where m.trip_id = t.id and m.removed_at is null),
         i.invited_by, case when public.name_allowed(p.name) then p.name end, u.email::text,
         exists (
           select 1 from public.trip_members m
           join public.user_blocks b on b.blocked = m.user_id and b.blocker = auth.uid()
           where m.trip_id = t.id and m.removed_at is null
         )
  from public.trip_invites i
  join public.trips t on t.id = i.trip_id and t.deleted_at is null
  left join auth.users u on u.id = i.invited_by
  left join lateral (select public.person_name(i.invited_by, t.id) as name) p on true
  where i.email = public.my_confirmed_email() and i.declined_at is null
    and (i.invited_by is null or not public.are_blocked(auth.uid(), i.invited_by))
    and not exists (
      select 1 from public.trip_members m
      where m.trip_id = t.id and m.user_id = auth.uid() and m.removed_at is null
    )
  order by i.created_at desc, t.id;
$$;

revoke execute on function name_allowed, check_trip_name, check_traveler_name from public, anon, authenticated;

-- When the email about the report went out (apps/web/src/lib/reports/alert.ts).
alter table content_reports add column alerted_at timestamptz;
create index on content_reports (created_at) where alerted_at is null;
