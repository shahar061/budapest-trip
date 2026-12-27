-- The mobile app also speaks German, Spanish, Brazilian Portuguese ('pt') and Italian.
-- The website shows English for these (apps/web/src/i18n/locales.ts). Apply this only once that
-- code is deployed: the website before it can't open a page for an account with one of them.
alter table user_settings drop constraint user_settings_locale_check;
alter table user_settings add constraint user_settings_locale_check
  check (locale in ('he', 'en', 'de', 'es', 'pt', 'it'));
