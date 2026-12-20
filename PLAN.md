# Waseelah - build plan

Sector-based donation and surplus-redistribution app for Islamabad. Flutter + Supabase, Clean Architecture, Riverpod.

## Architecture in one picture
```
presentation (widgets, Riverpod notifiers, go_router)  ->  domain (entities, repository interfaces, use cases, state machine)
                                                                         ^
data (DTO models, Supabase data sources, repository implementations) ----+      (dependencies point inward only)
core/di/composition_root.dart is the single place where interfaces are bound to Supabase classes.
```
Full detail: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). **Handover and remaining work: [DEVELOPER_GUIDE.md](DEVELOPER_GUIDE.md).**

## Phase checklist
- [x] **Phase 0** - project, packages, folder structure, theme, DI container, UseCase / Failure / Result, `.env` config, README, SQL migrations + RLS + seed (database rules smoke-tested on PostGIS: `bash supabase/tests/run.sh`)
- [x] **Phase 1** - auth end to end (email + phone OTP), role selection + registration, profiles, admin-approval gate, role-based router guard, EN/UR strings, unit + widget tests
- [x] **Phase 2** - sectors UI, location + map (flutter_map behind `MapService`), candidate registration per sector, nearby candidates (PostGIS RPC already in `0003`)
- [x] **Phase 3** - requests: create, realtime feed, filters, detail page with timeline, request state machine (domain) + tests
- [x] **Phase 4** - offers + surplus listings, provider dashboards, expiry countdown, lifecycle with proof-photo upload
- [x] **Phase 5** - donor offers, in-app notifications, reports, admin dashboard; push-ready (Edge Function written, `PushService` interface). **Open:** bind a real FCM `PushService` + deploy the webhook (see DEVELOPER_GUIDE.md section 8)
- [ ] **Phase 6** - polish, Urdu completeness, impact stats, remaining tests, release APK, bug sweep

## Done in the backend ahead of the Flutter work
All business rules that must be atomic already live in Postgres (`supabase/migrations/0003_functions.sql`): `create_request`, `make_offer`, `accept_offer`, `advance_request` (state machine + proof requirement + rate limit), donation offers, admin actions, expiry sweep, PostGIS RPCs. Privacy (phone / exact address hidden until an offer is accepted) is enforced by RLS in `0004_rls.sql`.
