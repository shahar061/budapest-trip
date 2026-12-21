-- Per-person settings that follow the user to every device (web and phone).
--
-- locale is the app language: 'he' or 'en', or null to follow the device's own language.
-- prefs holds later account-wide settings (default home currency, distance units) without a new
-- migration each time. Settings that only make sense on one device (reminder times, map style)
-- stay on that device.

create table user_settings (
  user_id uuid primary key references auth.users (id) on delete cascade default auth.uid(),
  locale text check (locale in ('he', 'en')),
  prefs jsonb not null default '{}'::jsonb check (jsonb_typeof(prefs) = 'object'),
  updated_at timestamptz not null default now()
);

alter table user_settings enable row level security;
create policy "own settings" on user_settings for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
