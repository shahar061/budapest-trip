-- Each person's permission to send what they import to the outside AI that reads it (OpenRouter and
-- Google). Null: never given, or taken back. The import route refuses to start without it.
--
-- It covers the services named in the question. If another one starts receiving imports, set the
-- column to null for everyone in that change's migration, so the app asks again.
--
-- Written by the person through the existing "own settings" policy.

alter table user_settings add column ai_import_allowed_at timestamptz;
