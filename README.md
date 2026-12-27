# Tripalm

Trip planner for any destination, with several trips side by side: schedule, attraction pool, map, timeline + PDF, expenses, documents, and TikTok/Reels import.

## Layout

| Path | What |
|------|------|
| `apps/web` | Next.js 16 app (App Router, Tailwind 4, RTL Hebrew), installable as a PWA |
| `apps/mobile` | Flutter app for iOS and Android on the same Supabase project, with Google and Apple sign-in ([its README](apps/mobile/README.md)) |
| `packages/core` | Shared Zod schemas, money helpers, LLM prompts — no UI, so a future Expo app can reuse it |
| `supabase/` | Migrations (schema, RLS, storage bucket, realtime) |

## Run locally

Requires Node 22+ and Docker (for the local Supabase stack).

```bash
pnpm install
pnpm db:start                 # prints the local API URL and anon key
cp apps/web/.env.example apps/web/.env.local   # fill in the key and your two emails
pnpm dev
```

Local Google sign-in needs the Google provider turned on in the local Supabase config, or point `.env.local` at the hosted project.

Video imports need `OPENROUTER_API_KEY`. Instagram Reel links also need `APIFY_TOKEN` (an [Apify](https://apify.com) API token; Instagram refuses logged-out server fetches). Without it, Reels fall back to the post caption and ask for a file upload. TikTok links go through tikwm.com and need no key.

Directions between a day's stops need `HERE_API_KEY` (a free [HERE](https://platform.here.com) key with Routing and Public Transit enabled; the base plan includes 5,000 transit and 30,000 walk/car routes a month). Answers are cached per trip in `route_legs`. Without the key, each leg still has Google Maps and Apple Maps buttons. Calls to HERE are counted per month in `route_usage` and per person in `map_uses`. The limits are in `map_limits` and can be changed from the SQL editor: 90% of the free monthly amounts for the whole app, plus a daily and a monthly limit per person. Past them, legs show only the map buttons. Place search uses the same key (Geocoding & Search enabled).

The mobile trip header shows a photo of the trip's first city from [Unsplash](https://unsplash.com/developers). It needs `UNSPLASH_ACCESS_KEY` (an Unsplash app's Access Key; a new app's demo limit of 50 requests an hour is enough, since each trip searches once and keeps the photo in `trips.cover_photo`). Without the key, the header is plain violet.

## How access works

- Sign-in is Google only (Supabase OAuth). After Google, `/auth/callback` lets the user in if their email is in `ALLOWED_EMAILS`, has a pending trip invite or is already on a trip (checked with the service-role key, so inviting a companion needs no redeploy). Anyone else is signed out and told to ask for an invite. A Google account with the same email as an existing user joins that user, so trips carry over.
- Anyone signed in can create a trip on `/setup` and enter a companion's email. The companion sees an invitation in the app and on the website once they sign in with that (confirmed) email, and is on the trip only after accepting it. Until then they see just the trip's name, dates, number of travelers and who invited them.
- **Reports and blocks** are in the mobile app: on a traveler, an invitation, and anything someone else added. A block stops invitations both ways, and the blocked person isn't told. People can unblock in Settings. The rules are in `20261229000000_invite_consent.sql`.
- **Handling reports:** they are rows in `content_reports`, which only the service role can read, with a copy of the reported content as it was. A new report sends an email to the contact address (at once, or with the daily cron if that failed). It holds no names or content; open the report in the Supabase dashboard: `select * from content_reports where handled_at is null order by created_at;`. Remove what breaks the terms, or ban the account (Authentication > Users > Ban user), then set `handled_at = now()`. Delete handled reports once they are no longer needed: the privacy policy promises it.
- **Report emails** go through the contact address's own Gmail account. They need `REPORT_ALERT_GMAIL_APP_PASSWORD` in Vercel: turn on 2-Step Verification for that Google account, then create an app password at https://myaccount.google.com/apppasswords. `REPORT_ALERT_TO` sends them to another address. Without the password reports are still saved, and are emailed once it is set.
- **Offensive names:** a trip's or a traveler's name can't contain a word from `blocked_name_words` (`20261229000001_name_filter_report_alerts.sql`), because an invitation shows them to people who aren't on the trip. Add or delete words there, no deploy needed.
- **Terms of use** are at `/terms`. The app asks every account to agree before it opens (`user_settings.terms_version`), and signing in on the website counts as agreeing. After a change that needs a new agreement, raise `TERMS_DATE` in `apps/web/src/lib/legal.ts` and `termsVersion` in `apps/mobile/lib/src/safety/terms.dart` together.
- Anyone signed in can import: 5 free imports per trip and 10 per person in 12 months. Trips in `trip_unlocks` and people in `user_plans` have no such limit.
- Before a person's first import the app asks permission to send it to outside AI (Apple guideline 5.1.2(i)), and Settings takes it back. The answer is `user_settings.ai_import_allowed_at`, and the import route refuses without it. The question names the companies, not the models: when a new company starts receiving imports, change the text in the app, the website and the policy, and set the column to null for everyone so they are asked again.
- Imports spend paid credits, so all of them together stop at a monthly cap ($25 to start with, UTC months), unlimited trips included. Change it, or stop fetching TikTok and Instagram videos (their captions are read instead), from Supabase's SQL editor; the next import follows, with no deploy:

  ```sql
  update import_settings set monthly_cap_usd = 40 where id;
  update import_settings set video_download = false where id;
  select import_spend_this_month();
  ```
- **Deleting an account** happens in the mobile app (Settings), through `POST /api/account/delete`. For each shared trip they organize, the person picks a new organizer or deletes it for everyone. Trips only they are on and documents they uploaded go right away. The rest of what they added to shared trips stays without their name: a random id takes their place, so expenses still add up. The steps are in `apps/web/src/lib/account/delete.ts` and `20261227000000_delete_account.sql`.
- Apple also wants the app's Sign in with Apple access ended when an account is deleted. That needs `APPLE_TEAM_ID`, `APPLE_SIGN_IN_KEY_ID` and `APPLE_SIGN_IN_PRIVATE_KEY` (the contents of the `.p8` file) of a key with Sign in with Apple turned on (Apple Developer > Keys). Without them the account is still deleted, and the app tells the person how to remove it from their Apple Account.
- **Public website:** signed-out visitors to `/` get the home page (`app/[locale]/welcome`, shown there by `src/proxy.ts`), and signed-in people get their trips. `/support` is the support address for both stores. Google's sign-in review reads the home page, so it must stay open to everyone, explain what account details are for and link to the privacy policy. When the apps are in the stores, fill in `APP_STORE_URL` and `GOOGLE_PLAY_URL` in `apps/web/src/lib/legal.ts`: download buttons then replace "Coming to iPhone and Android". The import limits are also written in `support/content.ts`.
- `/privacy`, `/terms` and `/delete-account` are public, for the app and the stores (`?lang=he` or `?lang=en`). The developer's name and contact email are in `apps/web/src/lib/legal.ts`. The policy lists every service that receives something, so update `privacy/content.ts` when that changes.
- Every table is scoped by `trip_id` and protected by RLS through `trip_members`.
- **Google setup:** create an OAuth client (Web application) in Google Cloud Console with the redirect URI `https://<project-ref>.supabase.co/auth/v1/callback`, then enable the Google provider in Supabase (Authentication > Sign In / Providers) with its client ID and secret. Add `https://<your-domain>/auth/callback` (and `http://localhost:3000/auth/callback` for dev) to Supabase's Redirect URLs.
