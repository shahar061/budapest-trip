-- The app also speaks German, Spanish, Brazilian Portuguese ('pt') and Italian.
alter table user_settings drop constraint user_settings_locale_check;
alter table user_settings add constraint user_settings_locale_check
  check (locale in ('he', 'en', 'de', 'es', 'pt', 'it'));
