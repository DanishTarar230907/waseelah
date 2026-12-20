# Waseelah (وسیلہ)

Connects surplus food, clothes and ration to street-level people in need across Islamabad, through volunteer **candidates** organised by **sector** (F-7, G-9, I-8 ...). Providers (NGOs, soup kitchens, bakeries, marts, hotels) answer candidates' requests; donors can offer directly to a candidate; admins verify everyone who acts on behalf of others.

Flutter 3.38 / Dart 3.10, Riverpod, go_router, Supabase (Auth, Postgres + PostGIS, Realtime, Storage).

## Status
See [PLAN.md](PLAN.md). Phases 0-5 are done (push delivery via FCM still to be wired): backend, auth and approval gate, map + nearby search, requests with realtime feed and timeline, offers, surplus listings and provider dashboards. **Phase 6 (polish, Urdu audit, impact stats, release) and the FCM wiring are open: start with [DEVELOPER_GUIDE.md](DEVELOPER_GUIDE.md).**

## Setup (about 5 minutes)
1. **Create a Supabase project** at supabase.com.
2. In the Supabase SQL editor paste the whole of `supabase/setup_all.sql` (migrations 0001-0009 + seed: sectors and demo accounts) and press **Run** once. Regenerate it with `bash supabase/build_setup.sh` after editing a migration.
   Realtime and storage buckets are created by the migrations; enable *Email* auth (and optionally *Phone*) under Authentication -> Providers. For quick testing turn **Confirm email** off.
3. `copy .env.example .env` and fill `SUPABASE_URL` and `SUPABASE_ANON_KEY` (Project Settings -> API).
4. `flutter pub get` then `flutter run` (add `-d chrome` / `-d windows` / a device id).

Demo logins (password `Demo@1234`): `admin@`, `donor@`, `candidate@`, `candidate2@`, `org@`, `business@` + `waseelah.test`.

## Commands
| | |
|---|---|
| Analyze | `flutter analyze` |
| Unit + widget tests | `flutter test` |
| Database rule tests (needs Docker) | `bash supabase/tests/run.sh` |
| Regenerate translations | `flutter gen-l10n` |
| Release APK | `flutter build apk --release` |

## Project layout
`lib/core` (theme, router, DI composition root, Result/Failure/UseCase, shared widgets) and `lib/features/<feature>/{domain,data,presentation}`. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Assumptions: [ASSUMPTIONS.md](ASSUMPTIONS.md). Ideas: [ROADMAP.md](ROADMAP.md).

## Safety
Please never photograph the faces of people in need - the app reminds users of this. Phone numbers and exact addresses stay hidden until an offer is accepted (enforced by Row Level Security).
