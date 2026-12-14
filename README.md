# הטיולים שלנו (Our trips)

Trip planner for any destination, with several trips side by side: schedule, attraction pool, map, timeline + PDF, expenses, documents, and TikTok/Reels import.

## Layout

| Path | What |
|------|------|
| `apps/web` | Next.js 16 app (App Router, Tailwind 4, RTL Hebrew), installable as a PWA |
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

Sign-in emails from the local stack land in Mailpit at http://127.0.0.1:54324.

Video imports need `OPENROUTER_API_KEY`. Instagram Reel links also need `APIFY_TOKEN` (an [Apify](https://apify.com) API token; Instagram refuses logged-out server fetches). Without it, Reels fall back to the post caption and ask for a file upload. TikTok links go through tikwm.com and need no key.

Directions between a day's stops need `HERE_API_KEY` (a free [HERE](https://platform.here.com) key with Routing and Public Transit enabled; the base plan includes 5,000 transit and 30,000 walk/car routes a month). Answers are cached per trip in `route_legs`. Without the key, each leg still has Google Maps and Apple Maps buttons. Calls to HERE are counted per month in `route_usage` and stop at 90% of the free amounts (4,500 transit, 27,000 walk/car), after which legs show only the map buttons until the next month.

## How access works

- Emails in `ALLOWED_EMAILS` get a sign-in link, and so does any email with a pending trip invite or already on a trip (checked with the service-role key, so inviting a companion needs no redeploy).
- Anyone signed in can create a trip on `/setup` and enter a companion's email; the companion joins the trip automatically on first sign-in.
- Every table is scoped by `trip_id` and protected by RLS through `trip_members`.
- **Sign-in switch:** set `NO_LOGIN_EMAIL` to an existing user's email to turn sign-in off. Any visitor without a session is signed in as that user on the spot (a one-time token from the service role, no email sent), so they see and edit that user's trips. `/login` and `/access` redirect home while it is set. Unset it and redeploy to bring sign-in back. Anyone with the URL gets full access while it is on.
