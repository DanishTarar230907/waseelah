# Assumptions

1. **Supabase project is created by the owner**; the app reads `SUPABASE_URL` / `SUPABASE_ANON_KEY` from `.env`. Without them the app shows a setup screen instead of crashing.
2. **Roles**: donor, candidate, organization, business, admin. Admin accounts are never self-registered (the signup trigger downgrades a requested `admin` to `donor`); create them in the Supabase dashboard or promote via SQL.
3. **Approval**: donors are approved automatically. Candidates, organizations and businesses start as `pending` and are held on a "waiting for approval" screen until an admin approves them. This is enforced in the database (`is_verified_user` checks inside every RPC and RLS policy), not only in the UI.
4. **Sector centres are approximate** (one latitude per letter, one longitude per number) - good enough for "nearest sector" suggestions, not for surveying. Admins can edit them.
5. **Privacy model**: public tables hold only coarse locations (~200 m grid). Exact location, address hint and phone numbers sit in `request_private` / `private_contacts` and become visible only to the two parties of an *accepted* offer (and admins).
6. **Rate limit**: 5 requests per candidate per rolling 24 h (database check in `create_request`).
7. **Request expiry**: open/offered requests expire after 3 days (`expires_at`); `expire_stale()` runs every 10 min if `pg_cron` is enabled, otherwise call it from a scheduled Edge Function.
8. **Email confirmation**: works with confirmation on or off. With it on, registration shows "check your email" instead of signing in.
9. **Phone OTP** is implemented in the app, but needs an SMS provider (e.g. Twilio) enabled in Supabase Auth. Phone-only sign-ups become donors.
10. **Maps**: `flutter_map` + OpenStreetMap tiles (no API key). Google Maps can be added behind the `MapService` interface later.
11. **Demo accounts** (seed.sql) all use password `Demo@1234` and are for development only.
12. **Targets**: Android first; web and Windows builds work for development. iOS is not configured.
