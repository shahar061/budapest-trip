# Budapest trip

Trip planner for two: schedule, attraction pool, map, timeline + PDF, expenses, documents, and TikTok/Reels import.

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

## How access works

- Only emails in `ALLOWED_EMAILS` get a sign-in link.
- The first person to sign in creates the trip on `/setup` and enters the partner's email; the partner joins the trip automatically on first sign-in.
- Every table is scoped by `trip_id` and protected by RLS through `trip_members`.
