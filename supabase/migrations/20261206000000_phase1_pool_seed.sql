-- Phase 1: price on places, and a starter pool of Budapest suggestions for every trip.

alter table places add column price text;

-- Inserts the starter pool into a trip, once. Internal: called by create_trip and by this migration.
-- Gellért Baths are left out on purpose: they are closed for renovation.
create function seed_trip_places(p_trip uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.places where trip_id = p_trip and source = 'suggestion') then
    return;
  end if;

  insert into public.places (trip_id, name, category, address, lat, lng, notes, source)
  select p_trip, s.name, s.category::public.place_category, s.address, s.lat, s.lng, s.notes, 'suggestion'
  from (values
    -- Baths
    ('מרחצאות סצ׳ני', 'baths', 'Állatkerti krt. 9-11, 1146', 47.5187, 19.0818,
      'Széchenyi Gyógyfürdő · הבריכות החיצוניות החמות בפארק העיר. נחמד במיוחד בערב קר.'),
    ('מרחצאות רודאש', 'baths', 'Döbrentei tér 9, 1013', 47.4892, 19.0505,
      'Rudas Gyógyfürdő · חמאם עות׳מאני מהמאה ה-16 וג׳קוזי על הגג מול הדנובה.'),
    ('מרחצאות לוקאץ׳', 'baths', 'Frankel Leó út 25-29, 1023', 47.5195, 19.0362,
      'Lukács Gyógyfürdő · מרחצאות מקומיים ושקטים יותר, בצד בודה.'),
    -- Sights
    ('בניין הפרלמנט', 'sight', 'Kossuth Lajos tér 1-3, 1055', 47.5072, 19.0458,
      'Országház · סיורים מודרכים בפנים; מומלץ להזמין כרטיס מראש.'),
    ('מצודת בודה', 'sight', 'Szent György tér 2, 1014', 47.4962, 19.0395,
      'Budavári Palota · הגלריה הלאומית ותצפית על פשט.'),
    ('מבצר הדייגים', 'sight', 'Szentháromság tér, 1014', 47.5022, 19.0348,
      'Halászbástya · תצפית על הפרלמנט והנהר. יפה בזריחה ובשקיעה.'),
    ('כנסיית מתיאש', 'sight', 'Szentháromság tér 2, 1014', 47.5018, 19.0340,
      'Mátyás-templom · גג רעפים צבעוני, צמוד למבצר הדייגים.'),
    ('בזיליקת סנט סטיבן', 'sight', 'Szent István tér 1, 1051', 47.5008, 19.0540,
      'Szent István-bazilika · אפשר לעלות לכיפה לתצפית.'),
    ('גשר השלשלאות', 'sight', 'Széchenyi Lánchíd, 1051', 47.4988, 19.0437,
      'Széchenyi Lánchíd · הליכה בין פשט לבודה, מואר בלילה.'),
    ('הנעליים על גדת הדנובה', 'sight', 'Id. Antall József rkp., 1054', 47.5044, 19.0448,
      'Cipők a Duna-parton · אנדרטה לזכר היהודים שנרצחו על גדת הנהר ב-1944-45.'),
    ('כיכר הגיבורים', 'sight', 'Hősök tere, 1146', 47.5150, 19.0776,
      'Hősök tere · בקצה שדרות אנדרשי, ליד פארק העיר.'),
    ('טירת ויידהוניאד', 'sight', 'Vajdahunyad sétány, 1146', 47.5150, 19.0816,
      'Vajdahunyad vára · טירה בפארק העיר; בחורף יש ליד משטח החלקה על הקרח.'),
    ('בית הכנסת ברחוב דוהאני', 'sight', 'Dohány u. 2, 1074', 47.4958, 19.0607,
      'Dohány utcai zsinagóga · בית הכנסת הגדול באירופה, עם מוזיאון וגן זיכרון.'),
    ('הציטדלה והר גלרט', 'sight', 'Citadella sétány, 1118', 47.4870, 19.0467,
      'Citadella · עלייה רגלית לתצפית הכי רחבה על העיר.'),
    ('בית האופרה', 'sight', 'Andrássy út 22, 1061', 47.5027, 19.0584,
      'Magyar Állami Operaház · סיורים קצרים ביום, הופעות בערב.'),
    ('האי מרגיט', 'sight', 'Margitsziget, 1138', 47.5265, 19.0475,
      'Margitsziget · פארק על אי באמצע הדנובה, טוב להליכה.'),
    -- Markets
    ('השוק הגדול', 'market', 'Vámház krt. 1-3, 1093', 47.4870, 19.0586,
      'Nagy Vásárcsarnok · פפריקה, נקניקים ולנגוש בקומה העליונה. סגור בימי ראשון.'),
    ('שוק חג המולד בכיכר ורשמרטי', 'market', 'Vörösmarty tér, 1051', 47.4967, 19.0509,
      'Vörösmarty téri karácsonyi vásár · יין חם, קירטוש-קלאץ׳ ודוכני מלאכת יד.'),
    ('שוק האדוונט ליד הבזיליקה', 'market', 'Szent István tér, 1051', 47.5007, 19.0530,
      'Adventi Bazár · מופע אורות על חזית הבזיליקה ומשטח החלקה קטן.'),
    -- Food
    ('קפה ניו יורק', 'food', 'Erzsébet krt. 9-11, 1073', 47.4985, 19.0704,
      'New York Kávéház · בית קפה מפואר במיוחד. יש תור, כדאי להגיע מוקדם.'),
    ('ז׳רבו', 'food', 'Vörösmarty tér 7-8, 1051', 47.4970, 19.0496,
      'Gerbeaud · קונדיטוריה היסטורית; לנסות עוגת דובוש.'),
    ('קרוואן סטריט פוד', 'food', 'Kazinczy u. 18, 1075', 47.4977, 19.0632,
      'Karaván · מתחם פודטראקים ברובע היהודי, כולל לנגוש.'),
    ('קונדיטוריה רוסוורם', 'food', 'Szentháromság u. 7, 1014', 47.5026, 19.0331,
      'Ruszwurm Cukrászda · הקונדיטוריה הוותיקה בעיר, ברובע המצודה.'),
    -- Nightlife
    ('סימפלה קרט', 'nightlife', 'Kazinczy u. 14, 1075', 47.4970, 19.0633,
      'Szimpla Kert · בר החורבות המפורסם. ביום ראשון בבוקר יש שוק איכרים.'),
    ('גוזדו אודבר', 'nightlife', 'Király u. 13, 1075', 47.4980, 19.0591,
      'Gozsdu udvar · מעבר חצרות עם ברים ומסעדות.'),
    -- Shopping
    ('רחוב ואצי', 'shopping', 'Váci utca, 1052', 47.4935, 19.0535,
      'Váci utca · רחוב הקניות הראשי, מכיכר ורשמרטי עד השוק הגדול.')
  ) as s(name, category, address, lat, lng, notes);
end $$;

revoke execute on function seed_trip_places(uuid) from public, anon, authenticated;

-- create_trip now seeds the pool too.
create or replace function create_trip(p_name text, p_start date, p_end date)
returns uuid language plpgsql security definer set search_path = '' as $$
declare t uuid;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  insert into public.trips (name, start_date, end_date, created_by)
    values (p_name, p_start, p_end, auth.uid()) returning id into t;
  insert into public.trip_members (trip_id, user_id) values (t, auth.uid());
  perform public.seed_trip_places(t);
  return t;
end $$;

-- Trips created before this migration get the pool as well.
select seed_trip_places(id) from trips;
