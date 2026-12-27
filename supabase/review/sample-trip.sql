-- The sample trip for App Store and Google Play reviewers. Run by hand in the SQL editor, before
-- each submission: the trip starts 10 days after the run, so its countdown, weather and plan are fresh.
--
-- First make the accounts in Supabase > Authentication > Users > Add user, with "Auto Confirm User"
-- on: one for each store (a reviewer may delete theirs while testing that), and one for the travel
-- companion, whose password nobody needs. This repository is public: never write a password here.
-- Then set the two emails below, run it, and run it again with the other store's email.
--
-- Running it again moves the account's trips to "Recently deleted" and makes a new one. It refuses
-- accounts that have signed in with Google or Apple, so it can't touch a real person's trips.

do $$
declare
  v_reviewer_email text := 'REVIEWER_EMAIL';
  v_companion_email text := 'COMPANION_EMAIL';
  v_me uuid;
  v_friend uuid;
  v_trip uuid;
  v_start date := current_date + 10;
  v_stay uuid;
begin
  select id into v_me from auth.users where lower(email) = lower(v_reviewer_email);
  select id into v_friend from auth.users where lower(email) = lower(v_companion_email);
  if v_me is null or v_friend is null then raise exception 'make both accounts first (see the top of this file)'; end if;
  if v_me = v_friend then raise exception 'the reviewer and the companion must be two accounts'; end if;
  if exists (select 1 from auth.identities where user_id in (v_me, v_friend) and provider <> 'email') then
    raise exception 'one of these accounts belongs to a real person';
  end if;

  update public.trips set deleted_at = now(), deleted_by = v_me where created_by = v_me and deleted_at is null;

  -- Reviewers must be able to try imports, however many the last ones used up.
  perform public.set_user_plan(v_reviewer_email, 'free');

  insert into public.trips (
    name, start_date, end_date, destination, country_code, lat, lng, bbox, timezone,
    local_currency, home_currency, created_by
  ) values (
    'Budapest with Maya', v_start, v_start + 4, 'Budapest', 'HU', 47.4979, 19.0402,
    array[18.92, 47.35, 19.34, 47.62], 'Europe/Budapest', 'HUF', 'EUR', v_me
  ) returning id into v_trip;
  insert into public.trip_members (trip_id, user_id, display_name, created_at) values
    (v_trip, v_me, 'Alex', now()),
    (v_trip, v_friend, 'Maya', now() + interval '1 second');

  insert into public.places (trip_id, name, category, address, lat, lng, notes, created_by)
  select v_trip, p.name, p.category::public.place_category, p.address, p.lat, p.lng, p.notes,
         case when p.by_friend then v_friend else v_me end
  from (values
    ('Fisherman''s Bastion', 'sight', 'Szentháromság tér, 1014', 47.5022, 19.0348, 'Best view of the Parliament', false),
    ('Matthias Church', 'sight', 'Szentháromság tér 2, 1014', 47.5018, 19.0340, 'Next to the Bastion', false),
    ('Buda Castle', 'sight', 'Szent György tér 2, 1014', 47.4962, 19.0395, null, true),
    ('Széchenyi Chain Bridge', 'sight', 'Széchenyi Lánchíd, 1051', 47.4988, 19.0437, 'Lit up at night', true),
    ('Hungarian Parliament', 'sight', 'Kossuth Lajos tér 1-3, 1055', 47.5072, 19.0458, 'Book the guided tour ahead', false),
    ('St. Stephen''s Basilica', 'sight', 'Szent István tér 1, 1051', 47.5008, 19.0540, null, false),
    ('Széchenyi Baths', 'baths', 'Állatkerti krt. 9-11, 1146', 47.5187, 19.0818, 'Bring flip-flops', true),
    ('Heroes'' Square', 'sight', 'Hősök tere, 1146', 47.5150, 19.0776, null, false),
    ('Great Market Hall', 'market', 'Vámház krt. 1-3, 1093', 47.4870, 19.0586, 'Closed on Sundays', true),
    ('New York Café', 'food', 'Erzsébet krt. 9-11, 1073', 47.4985, 19.0704, 'Go early, there is a line', true),
    ('Hungarian State Opera', 'sight', 'Andrássy út 22, 1061', 47.5027, 19.0584, null, false),
    ('Margaret Island', 'sight', 'Margitsziget, 1138', 47.5265, 19.0475, 'Rent a bike', true)
  ) as p (name, category, address, lat, lng, notes, by_friend);

  -- The plan. The Opera and Margaret Island stay in the pool, to try adding a place to a day.
  insert into public.itinerary_items (trip_id, day, start_time, duration_minutes, sort_order, kind, place_id, travel_mode, created_by)
  select v_trip, v_start + i.day, i.at::time, i.minutes, i.sort, 'place', p.id, i.mode, v_me
  from (values
    (0, '16:00', 60, 1000, 'St. Stephen''s Basilica', null),
    (0, '17:30', 45, 2000, 'Széchenyi Chain Bridge', 'walk'),
    (1, '09:30', 60, 1000, 'Fisherman''s Bastion', null),
    (1, '10:45', 45, 2000, 'Matthias Church', 'walk'),
    (1, '12:00', 120, 3000, 'Buda Castle', 'walk'),
    (2, '10:00', 75, 1000, 'Hungarian Parliament', null),
    (2, '13:00', 90, 2000, 'New York Café', 'transit'),
    (3, '09:30', 45, 1000, 'Heroes'' Square', null),
    (3, '10:30', 180, 2000, 'Széchenyi Baths', 'walk'),
    (4, '09:30', 90, 1000, 'Great Market Hall', null)
  ) as i (day, at, minutes, sort, place, mode)
  join public.places p on p.trip_id = v_trip and p.name = i.place;
  insert into public.itinerary_items (trip_id, day, sort_order, kind, title, created_by)
    values (v_trip, v_start + 2, 3000, 'note', 'Free evening: dinner by the river?', v_friend);

  insert into public.stays (trip_id, name, address, lat, lng, check_in, check_out, check_in_time, check_out_time,
                            confirmation, price, currency, payment, created_by)
  values (v_trip, 'Sample Hotel Budapest', 'Szent István tér, 1051 Budapest', 47.5007, 19.0530,
          v_start, v_start + 4, '15:00', '11:00', 'SAMPLE-1234', 480, 'EUR', 'paid', v_me)
  returning id into v_stay;

  insert into public.expenses (trip_id, amount, currency, rate_to_home, category, description, paid_by, spent_on, stay_id) values
    (v_trip, 480, 'EUR', 1, 'lodging', 'Sample Hotel Budapest', v_me, current_date, v_stay),
    (v_trip, 96, 'EUR', 1, 'transport', 'Airport transfers', v_friend, current_date, null),
    (v_trip, 26000, 'HUF', 0.0026, 'attractions', 'Parliament tour', v_friend, current_date, null);

  insert into public.checklist_items (trip_id, kind, section, title, due_days_before, per_person, auto, sort_order, created_by) values
    (v_trip, 'task', 'documents', 'Check that passports are valid', 14, true, null, 0, v_me),
    (v_trip, 'task', 'bookings', 'Book a hotel', 14, false, 'stays', 1, v_me),
    (v_trip, 'task', 'bookings', 'Book the Parliament tour', 7, false, null, 2, v_friend),
    (v_trip, 'task', 'money', 'Tell the bank about the trip', 3, true, null, 3, v_me),
    (v_trip, 'pack', 'clothes', 'Swimsuit and flip-flops', null, true, null, 4, v_friend),
    (v_trip, 'pack', 'gear', 'Power adapter', null, true, null, 5, v_me);
  insert into public.checklist_checks (item_id, trip_id, user_id)
    select id, v_trip, v_friend from public.checklist_items where trip_id = v_trip and title = 'Check that passports are valid';
end $$;
