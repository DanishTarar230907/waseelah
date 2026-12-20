# Waseelah - Developer Guide and Handover

Read this file first. It is written for a developer who has just cloned the repo and will finish **Phase 5 and Phase 6**.
It explains the product, the setup, the architecture, the conventions, the backend contract, what is already built,
what is left (with concrete tasks and acceptance criteria), and the traps we already fell into.

Other docs: [README.md](README.md) (quick start) | [PLAN.md](PLAN.md) (phase checklist) | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) (layers, ERD) | [ASSUMPTIONS.md](ASSUMPTIONS.md) | [ROADMAP.md](ROADMAP.md) (ideas beyond the MVP).

---

## 1. What Waseelah is

A sector-based donation and surplus-redistribution app for **Islamabad** (sectors such as F-7, G-9, I-8).
Volunteers called **candidates** work in a sector, find people in need on the street and post **requests**
(food, clothes or ration). **Providers** (organizations such as NGOs and soup kitchens, and businesses such as
bakeries, marts and hotels) answer those requests with **offers**, optionally from a **surplus listing**.
**Donors** can offer something directly to a nearby candidate. **Admins** verify everyone who acts on behalf of others.

### Roles
| Role | Registers by | Needs admin approval | Can do |
|---|---|---|---|
| donor | self | no (automatic) | browse requests, surplus and nearby candidates; send direct donation offers (Phase 5) |
| candidate | self | **yes** | set home spot, create requests, accept an offer, confirm receipt, distribute with proof photo, close |
| organization | self | **yes** | set branch spot, publish surplus, make offers, dispatch delivery |
| business | self | **yes** | same as organization |
| admin | **never self-registered** (created in the Supabase dashboard or promoted by SQL) | n/a | verify/ban users, moderate reports, see stats (Phase 5) |

Unapproved candidates and providers are held on a "waiting for approval" screen. This is enforced in the database
(`is_verified_user` inside every RPC and RLS policy), not only in the UI.

### Request lifecycle (the heart of the app)
```
open --(first offer)--> offered --(candidate accepts an offer)--> accepted --(provider)--> out_for_delivery
  |                        |                                          |
  +--> cancelled/expired   +--> open (all offers withdrawn)            +--> cancelled
out_for_delivery --(candidate)--> received --(candidate + PROOF PHOTO)--> distributed --(candidate)--> closed
```
The authoritative state machine is in Postgres (`request_transition_allowed`, `_apply_transition`, `advance_request`).
`lib/features/requests/domain/entities/request_state_machine.dart` mirrors it so the UI only offers legal moves.
**If you change one, change the other and the tests for both.**

### Privacy model (do not weaken)
- Public tables only hold a **coarse (~200 m grid) location** (`coarse_point`).
- Exact location, address hint and phone numbers live in `request_private` and `private_contacts`; they are visible only to the two parties of an *accepted* offer, and to admins.
- Photos are in **private** storage buckets and shown through short-lived signed URLs.
- The app reminds users never to photograph faces.

---

## 2. Status at handover

| Phase | Scope | State |
|---|---|---|
| 0 | project, packages, theme, DI, Result/Failure/UseCase, SQL schema + RLS + seed | done |
| 1 | auth (email + phone OTP), role selection, registration, approval gate, role guard, EN/UR | done |
| 2 | sectors, GPS + map (flutter_map behind `MapService`), nearby candidates/requests/providers, "set my spot" | done |
| 3 | requests: create, realtime feed, filters, detail with timeline, state machine | done |
| 4 | offers, surplus listings, provider dashboard, expiry countdown, proof-photo upload | done |
| 5 | donor offers, in-app notifications, admin dashboard, reports, FCM client + Edge Function | **done in code**; push still needs the device test in section 8 |
| **6** | **polish, Urdu completeness, impact stats, tests, release APK, bug sweep** | **TO DO (section 9)** |

Quality at handover: `flutter analyze` is clean, `flutter test` passes (83 tests), `flutter build web` compiles,
`bash supabase/tests/run.sh` passes (database rules). **The app has been verified by tests and builds, but not clicked
through end-to-end on a phone.** Do a manual pass early (section 10) and fix what you find.

Latest migration is **0008**. The Supabase project of the original author already has 0001-0008 applied.

---

## 3. Prerequisites and first run

1. **Flutter 3.38.x / Dart 3.10.x** (`flutter --version`). Android Studio or VS Code. Docker Desktop is optional (database tests).
2. **Create your own Supabase project** (free tier is fine). Do not share the original author's keys.
3. SQL editor: paste all of `supabase/setup_all.sql` and run it **once** on an empty project. This applies migrations 0001-0008 and the seed (22 sectors, 6 demo accounts, demo requests).
4. Authentication -> Providers: enable **Email**. For quick testing switch **Confirm email** off. Phone OTP needs an SMS provider (e.g. Twilio); skip it unless you are working on phone login.
5. `copy .env.example .env` (Windows) or `cp .env.example .env`, then fill `SUPABASE_URL` and `SUPABASE_ANON_KEY` from Project Settings -> API. Use the **anon** key only. **Never commit `.env`** (it is git-ignored) and never put the `service_role` key in the app.
6. `flutter pub get`, then `flutter run -d chrome` (or a device id). Without `.env` values the app shows a "Setup needed" screen instead of crashing.
7. Demo logins, password `Demo@1234`: `admin@`, `donor@`, `candidate@` (F-7), `candidate2@` (G-9), `org@` (F-8), `business@` (F-6), all `@waseelah.test`.
   If candidate/provider accounts show "waiting for approval", approve them as admin (SQL: `update profiles set verification = 'approved' where id = (select id from auth.users where email = 'candidate@waseelah.test');`, or use the admin dashboard once you build it).
8. Run the checks to confirm a healthy start: `flutter analyze` and `flutter test`.

### Supabase SQL rules (we lost hours to these)
- `setup_all.sql` is for an **empty** database only. Running it twice fails with `type "user_role" already exists`. To start over run `supabase/reset.sql` first, then `setup_all.sql`. Reset deletes all Waseelah data and demo users (storage buckets are kept; Supabase forbids deleting them via SQL).
- To add a new migration to an existing project, run **only that new file** (for example `0009_xxx.sql`) in the SQL editor.
- **Never run anything from `supabase/tests/` on Supabase.** Those files stub Supabase's own roles and schemas for a throw-away local Docker database (`role "anon" already exists` is the symptom).
- Run each script as its own query. Do not run `seed.sql` alone.
- After editing or adding a migration: `bash supabase/build_setup.sh` (regenerates `setup_all.sql`) and `bash supabase/tests/run.sh` (needs Docker; spins up a PostGIS container, applies everything and runs the rule checks).

---

## 4. Repository map

```
lib/
  main.dart                       app entry; shows SetupRequiredPage if .env is missing
  core/
    constants/app_config.dart     reads .env
    di/composition_root.dart      THE ONLY place interfaces are bound to Supabase classes (Riverpod providers)
    errors/failures.dart          sealed Failure hierarchy
    result/result.dart            sealed Result<T>: Success | Err, with .when/.isSuccess/.valueOrNull/.failureOrNull
    usecase/usecase.dart          UseCase<T,P>, StreamUseCase<T,P>, NoParams
    network/supabase_guard.dart   guardCall + mapException: Supabase exceptions -> Failure
    network/live_query.dart       liveQuery(): emit once, re-fetch on every Realtime change (views can't be subscribed to)
    router/route_guard.dart       pure role-guard function resolveRedirect + Routes (tested without Flutter)
    router/app_router.dart        go_router config
    router/dashboard_builder.dart which sections each role's dashboard shows
    storage/                      PhotoStorage + PhotoPicker interfaces and Supabase/ImagePicker implementations
    theme/app_theme.dart          Material 3 theme, AppColors
    utils/                        validators, locale controller, format.dart (distance, dates, remaining time)
    widgets/                      ErrorView, EmptyView, LoadingView, BusyButton, VerifiedBadge, ExpiryCountdown ...
  features/<feature>/{domain,data,presentation}
    auth  sectors  profile  map_location  candidates  requests  offers  surplus_listings   <- built
    donations  notifications  admin                                                        <- Phase 5 (empty folders; git does not store empty folders, create them)
  l10n/app_en.arb  app_ur.arb     translations (generated files app_localizations*.dart ARE committed)
supabase/
  migrations/0001..0008           schema, functions, RLS, storage, views, locations, offers/listings
  seed.sql  setup_all.sql  reset.sql  build_setup.sh
  tests/                          LOCAL DOCKER ONLY: stub + 10_rules.sql + run.sh
  functions/                      (empty) put Edge Functions here (Phase 5 push)
test/                             unit + widget tests, mirrors lib/ ; test/support/fakes.dart
```

---

## 5. Architecture rules (Clean Architecture, feature-first)

Dependencies point inward only: `presentation -> domain <- data`.

- **domain**: pure Dart. Entities (immutable, `Equatable`), repository **interfaces**, use cases, state machines, validation rules. No Flutter, no Supabase imports.
- **data**: DTO/model mapping, `*RemoteDataSource` (the only code calling `SupabaseClient`), `*RepositoryImpl` (wraps calls in `guardCall`, maps stream errors with `mapException`).
- **presentation**: Riverpod providers/notifiers, pages, widgets. Widgets call use cases through providers. **Widgets never touch a repository or Supabase directly.**
- **DI**: add a binding in `core/di/composition_root.dart` for every repository and use case. Tests override those providers.
- **Errors**: use cases return `Future<Result<T>>`; streams surface errors as `Failure` through the repository. UI shows them with `ErrorView(error: e, onRetry: ...)` or `showFailure(context, f)`. Never swallow errors, never show raw exceptions.
- **Validation lives in the domain** (for example `NewRequest.validate()`), so it is unit-tested and the use case rejects bad input before any network call. Form validators in the UI are only for instant feedback.
- **Realtime**: use `liveQuery(client, sources: [LiveSource('table', column:, value:)], fetch: ...)` in data sources. It emits once, then re-fetches after every change. Add new tables to the realtime publication in a migration if they are not yet in it (`requests, offers, delivery_events, notifications, donation_offers` already are, **if the `supabase_realtime` publication existed when migration 0004 ran** - check in Dashboard -> Database -> Publications).
- **Riverpod 3**: use `Notifier`, `AsyncNotifier`, `StreamProvider`, `FutureProvider`. **Do not use `StateProvider`** (removed). Providers that fail are auto-retried: in widget tests pass `ProviderScope(retry: (_, _) => null)` or `pumpAndSettle` will hang.
- **Routing**: add a route in `app_router.dart`. Pages shared by all signed-in roles must live under a prefix listed in `Routes.sharedPrefixes` (`route_guard.dart`; currently `/requests /offers /surplus /profile /notifications /sectors`); otherwise the role guard bounces the user to their role home (`/donor`, `/candidate`, ...). Put `new`/`mine` routes **before** `:id`.
- **Dashboards**: each role's home screen is a list of sections returned by `dashboardSections(profile)` in `core/router/dashboard_builder.dart`. Add your Phase 5 entry cards there.
- **Maps**: pages use only the `MapService` interface (`mapServiceProvider`). Do not import `flutter_map` outside `flutter_map_service.dart`.
- **Photos**: `PhotoStorage` (upload, signed URL) and `PhotoPicker` are interfaces; fake them in tests. Buckets: `request-photos`, `listing-photos`, `proof-photos`; path convention `<user_id>/<timestamp>.jpg` (RLS requires the first folder to be the user id).
- **SOLID mapping** and ERD are in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### Recipe: adding a feature (follow this order)
1. **Database first** if needed: new migration `00NN_name.sql` (RPC with `security definer` + `set search_path = public, extensions`, RLS policy, grants, view with `security_invoker = true`). Add checks to `supabase/tests/10_rules.sql`. Run `bash supabase/tests/run.sh`, then `bash supabase/build_setup.sh`.
2. **Domain**: entities, validation (`validate()` returns `ValidationFailure?`), repository interface, use cases.
3. **Data**: model (`fromJson`), remote data source, repository impl (`guardCall`).
4. **DI**: bindings in `composition_root.dart`.
5. **Presentation**: providers (controllers for actions with busy state), pages, widgets. Reuse `BusyButton`, `ErrorView`, `EmptyView`, `LoadingView`, `StatusChip`, `ExpiryCountdown`, `StorageImage`.
6. **Routing + dashboard entry**.
7. **Strings**: add keys to **both** `app_en.arb` and `app_ur.arb`, run `flutter gen-l10n`. No hard-coded user-facing strings in widgets.
8. **Tests** (section 11), `flutter analyze`, `flutter test`, commit.

### Mapping database errors
RPCs raise messages with a prefix; `supabase_guard.dart` maps them: `invalid_transition` -> `InvalidTransitionFailure`; `proof_required`, `rate_limited`, `invalid_location`, `invalid_listing`, `food_safety` -> `ValidationFailure`; `not_verified`, `forbidden`, SQLSTATE `42501` -> `PermissionFailure`; `P0002` -> `NotFoundFailure`; network errors -> `NetworkFailure`. When you add an RPC with a new error prefix, map it there.

---

## 6. Backend contract (what the Flutter code can call)

### RPCs (`supabase.rpc(name, params:)`)
| Function | Who | Purpose |
|---|---|---|
| `create_request(p_type,p_title,p_quantity,p_note,p_urgency,p_lat,p_lng,p_address_hint,p_photo_path)` | verified candidate | creates request + private row + first timeline event; max 5 per 24 h |
| `advance_request(p_request,p_to,p_proof,p_note)` | owner / accepted provider / admin | legal moves only; `distributed` requires `p_proof`; cancelling withdraws offers |
| `make_offer(p_request,p_message,p_eta,p_listing)` | verified provider | upsert one offer per provider/request; first offer moves request to `offered`; notifies candidate |
| `accept_offer(p_offer)` | request owner | accepts one, rejects the rest, request -> `accepted`, listing -> inactive; notifies provider |
| `withdraw_offer(p_offer)` | offer owner | pending only; request back to `open` if no pending offers remain |
| `create_surplus_listing(...)` | verified provider | uses the provider's saved branch spot; expiry <= 7 days; food-safe flag mandatory; max 20/day |
| `set_candidate_location`, `set_provider_location` | candidate / provider | public point snapped to ~200 m, exact point stored privately |
| `nearby_candidates`, `nearby_requests`, `nearby_providers`, `suggest_sector` | signed in | PostGIS searches (RLS applies) |
| `create_donation_offer(p_candidate,p_description,p_quantity,p_mode)` | donor | **Phase 5**; notifies the candidate |
| `respond_donation_offer(p_id,p_to)` | candidate (accept/decline/complete) or donor (cancel) | **Phase 5**; pending->accepted/declined/cancelled, accepted->completed/cancelled; notifies donor |
| `admin_set_verification(p_user,p_status)`, `admin_set_banned(p_user,p_banned)`, `admin_stats()` | admin | **Phase 5** |
| `candidate_stats(p_candidate)` | anyone (defaults to self) | impact numbers: `requests_total`, `distributed`, `people_served` (Phase 6) |
| `expire_stale()` | cron / admin | expires old open requests and listings; scheduled by `pg_cron` if enabled, otherwise via an Edge Function |

### Views and tables used from Dart
- Views: `requests_feed`, `candidate_directory`, `surplus_listings_view`, `offers_view`, `sectors_geo` (all `security_invoker`, so RLS applies).
- Tables read directly: `delivery_events`, `offers` (accepted provider lookup), `sectors`, `profiles`.
- **`notifications`**: rows are created only by the database (`_notify(...)`) when things happen (new offer, offer accepted, out for delivery, received, donation offer created/answered, account approved/rejected). Users can read their own and update only `read_at`.
- `device_tokens` (own rows, any operation) and `reports` (insert as reporter; admin reads/updates) have RLS but **no Dart code yet**.
- Writing to `profiles` is limited to `full_name, avatar_url, sector_id`; role, verification and ban only change through admin functions. Direct updates of candidate/provider location columns are revoked (use the RPCs).

### Seed data
22 sectors, 6 demo users, 4 demo requests (open, offered, out_for_delivery, closed), a bakery listing and a donor offer.

---

## 7. Conventions and working agreement

- **Phase order and commits**: finish a phase, then commit it as one commit: `Phase N: <summary>`. Run before every commit: `flutter analyze` (must print "No issues found"), `flutter test` (all green), and if you touched SQL `bash supabase/tests/run.sh`.
- **No placeholder TODOs in finished features.** If something cannot be done, say so in the commit message and in this file.
- Keep widgets small and use the shared widgets. Keep files in the feature folder structure above.
- User-facing text: English **and Urdu** for every new string. Urdu is right-to-left: use `EdgeInsetsDirectional`, `AlignmentDirectional`, avoid hard-coded left/right.
- Never store or log secrets, phone numbers or exact addresses. Never expose private data in public views.
- Branching: this repo uses `main`. For parallel work use feature branches and pull requests.
- Windows line-ending warnings (`LF will be replaced by CRLF`) from git are harmless.
- Android `AndroidManifest.xml` already has INTERNET, location and camera permissions.

---

## 8. PHASE 5 - delivered, and what is left

**Delivered (migration 0009 + Dart):** donor offers (`/donations`, "Offer a donation" in the candidate map sheet), in-app notifications
(bell with live unread count on every dashboard, `/notifications`, deep links to the request or donations page, mark read / mark all read),
reports (flag button on requests, listings and map sheets, `submit_report`), admin dashboard (`admin_stats` tiles, approval queue
`/admin/verifications`, users with ban/unban `/admin/users`, report moderation `/admin/reports`), a push architecture
(`PushService` interface with Firebase and no-op implementations, device tokens via `register_device_token` RPC, `pushRegistrationProvider`), and two Edge
Functions in `supabase/functions/` (`push-notification`, `expire-stale`).
**Run `supabase/migrations/0009_phase5.sql` on your Supabase project** (on its own, not `setup_all.sql`).

**Push (FCM) status:** the Flutter side is implemented. `FirebasePushService` (`lib/core/push/firebase_push_service.dart`) is bound in
`main.dart` whenever `Firebase.initializeApp()` succeeds (Android/iOS only, and only if `android/app/google-services.json` exists);
otherwise `NoopPushService` keeps push off and the app still works. Tapping a push opens the right screen (`pushNavigationProvider`).
Foreground pushes are not shown as banners: the bell updates live through Realtime instead.

**Set up push for your own Firebase project (5 steps):**
1. Firebase console -> create a project -> add an **Android app** with package name `com.waseelah` (the Gradle `applicationId`; if you
   register a different name, change `applicationId` in `android/app/build.gradle.kts` to match) -> download `google-services.json`
   into `android/app/`. The file is git-ignored on purpose; the build applies the Google Services plugin only when it exists.
2. Firebase console -> Project settings -> Service accounts -> generate a private key (JSON). This is **secret**: never commit it.
3. `supabase secrets set FCM_SERVICE_ACCOUNT='<the json>' FCM_PROJECT_ID=<project id> WEBHOOK_SECRET=<random string>`
4. `supabase functions deploy push-notification --no-verify-jwt` and `supabase functions deploy expire-stale --no-verify-jwt`.
5. Supabase dashboard -> Database -> Webhooks -> new webhook on table `notifications`, event INSERT, type Edge Function
   `push-notification`, header `Authorization: Bearer <WEBHOOK_SECRET>`. Schedule `expire-stale` every 10 min with the same header
   if `pg_cron` is not enabled.
Test: sign in on a real device (emulators need Google Play images), put the app in the background, accept an offer from another
account; the notification should arrive and open the request.

**Still open for Phase 5:** run the end-to-end push test above on a device and fix whatever it finds, and optionally show contact
details to both parties after a donation offer is accepted (needs a new RLS policy; see 8.1).

The original task list below is kept as the specification. Items marked above as delivered are done; the push parts of 8.2 are the open ones.

Create the empty feature folders first (`lib/features/donations`, `notifications`, `admin` each with `domain/{entities,repositories,usecases}`, `data/{models,datasources,repositories}`, `presentation/{pages,providers,widgets}`) and follow the recipe in section 5. The database side already exists (functions, tables, RLS, realtime); you mainly need Dart code, one Edge Function, and a couple of small migrations if you need extra queries.

### 8.1 Donor offers (direct donation to a candidate)
**Goal**: a donor finds a candidate nearby (Phase 2 "Near you" already lists candidates; tapping one opens a sheet) and offers goods; the candidate accepts or declines; donor can cancel.
- Domain: `DonationOffer` (id, donorId, candidateId, sectorId, description, quantity, mode `pickup|dropoff`, status `pending|accepted|declined|completed|cancelled`, createdAt), `NewDonationOffer.validate()` (description >= 3 chars, quantity 1..1000, mode required), repository, use cases `CreateDonationOffer`, `RespondDonationOffer` (guard legal transitions locally like `AdvanceRequest` does), `WatchMyDonationOffers` (donor sees own, candidate sees offers addressed to them: RLS `donations_read`).
- Data: `rpc('create_donation_offer')`, `rpc('respond_donation_offer')`, `liveQuery` on `donation_offers` (table, not a view; select with a join to `profiles(full_name)` or add a view `donation_offers_view` in migration 0009 with donor/candidate names).
- UI:
  - "Offer a donation" button in the candidate marker sheet (`marker_sheet.dart`) for donors, opening a form (description, quantity, pickup/dropoff).
  - Donor dashboard card -> "My donation offers" page (status chip, cancel while pending/accepted).
  - Candidate dashboard card -> "Donation offers" inbox with Accept / Decline / Mark completed.
  - Routes under a new shared prefix `/donations` (add to `Routes.sharedPrefixes`).
- **Privacy**: contacts are *not* revealed for donation offers by the current RLS. If the product needs phone sharing after acceptance, add a policy in a new migration modelled on `can_see_request_private`; do not expose `private_contacts` broadly.
- Acceptance: donor creates, candidate sees it live, accepts, donor sees "accepted" live, candidate completes; illegal moves are blocked in the UI and the use case; unit tests for validation + transitions + use cases; widget test for the form.

### 8.2 Notifications (in-app first, then push)
**In-app (required)**
- Domain `AppNotification` (id, title, body, data map, readAt, createdAt), repository, use cases `WatchNotifications`, `MarkNotificationRead`, `MarkAllRead`, `WatchUnreadCount`.
- Data: `liveQuery` on `notifications` filtered by the signed-in user id; mark read with `from('notifications').update({'read_at': now}).eq('id', id)` (the only column users may update).
- UI: bell icon with unread badge in the dashboard AppBar (edit `RoleDashboardPage`), `/notifications` page (route prefix already allowed), tap navigates using `data`: `request_id` -> `/requests/<id>`, `donation_offer_id` -> the donations page. Group by day, pull to refresh, empty state.
- Acceptance: accepting an offer in one session makes the provider's bell update live in another session.

**Push (FCM) - after in-app works**
- Add `firebase_core` + `firebase_messaging`, configure a Firebase project and `google-services.json` (never commit real secrets that are meant to be private; the Android `google-services.json` is normally committed, the **server key / service account is not**). Request notification permission (Android 13+), get the token, upsert it into `device_tokens` (`token` unique, `platform`), delete it on sign-out, and refresh on `onTokenRefresh`.
- Edge Function `supabase/functions/push-notification/index.ts` (Deno): triggered by a **Database Webhook on INSERT into `notifications`**, loads the user's `device_tokens` with the service role key, sends via the FCM HTTP v1 API, deletes tokens FCM reports as invalid. Store the Firebase service-account JSON as a Supabase **secret** (`supabase secrets set`), not in the repo.
- Handle foreground messages (show a snackbar/local banner) and tapped notifications (deep link with `go_router`).
- Also schedule `expire_stale()`: enable `pg_cron` (the migration schedules it automatically if the extension exists) **or** add a second Edge Function on a Supabase schedule that calls the RPC.
- Document the Firebase and webhook setup steps in `README.md` once done.
- If FCM cannot be configured in your environment, ship in-app notifications, say clearly in the commit and in `PLAN.md` that push is pending, and leave the Edge Function code ready.

### 8.3 Admin dashboard
**Goal**: an admin can run the platform. The admin role currently only shows the request/surplus entry cards.
- **Overview** from `admin_stats()` (pending verifications, open requests, distributed, people served, open reports, active listings) as stat tiles, refreshed on pull-to-refresh and on realtime changes.
- **Verification queue**: list profiles with `verification = 'pending'` (role, name, sector, created date), Approve / Reject via `admin_set_verification`. Reading profiles is allowed for everyone; add a view `admin_pending_view` (migration 0009) if you need role/phone/sector details, and make sure only admins can select it (check `is_admin()` inside the view or revoke from others).
- **Users**: search, Ban / Unban via `admin_set_banned` (admins cannot be banned).
- **Reports moderation**: users need a "Report" action on requests, offers, listings and people (insert into `reports` with `target_type` + `target_id` + `reason`; enums are `report_target`, `report_status` in migration 0001). Admin lists open reports, opens the target, then resolves/dismisses (`update reports set status` is allowed for admins).
- **Request oversight**: from a request detail page an admin can already cancel/expire/close (state machine). Add a list filtered to "stuck" requests if useful.
- **Sectors**: optional editing of sector centres (document if skipped).
- Routes under `/admin` (the admin role home is `/admin`, so no prefix change needed); guard stays role-based. Add tiles to `dashboardSections` for `UserRole.admin`.
- Acceptance: a pending candidate is approved by the admin and immediately gets past the waiting screen; a banned user is blocked; stats match the data; widget tests for the queue and a use-case test for each admin action. Admin functions must stay server-enforced (they already raise `forbidden` for non-admins; keep a DB test for any new admin SQL).

---

## 9. PHASE 6 - polish and release

1. **Urdu completeness**: run the app in Urdu on every screen; every string must come from the ARB files; check RTL layout, number formatting and overflow. Add a test that both ARB files have identical key sets (`flutter gen-l10n` warns on missing keys: treat warnings as failures).
2. **Impact stats**: candidate dashboard from `candidate_stats()` (requests, distributed, people served); donor/provider "your impact" (count of accepted offers/completed donations); optional per-sector leaderboard (see [ROADMAP.md](ROADMAP.md)).
3. **UX polish**: skeleton/loading states, consistent empty and error states, pull-to-refresh on every list, confirmation dialogs for destructive actions, form focus/keyboard handling, accessibility labels and 48 dp touch targets, dark theme check, offline behaviour (sectors are cached in SharedPreferences; show a clear offline banner for everything else).
4. **Performance and safety**: paginate feeds beyond 100 rows, dispose realtime channels (the `liveQuery` helper does), image compression is already 1280 px / quality 80, never log personal data.
5. **Tests**: raise coverage on the data layer (mock `RemoteDataSource`s, test model `fromJson`), add widget tests for create-request, offer sheet, detail page actions, admin queue; keep the DB rule tests growing with every new SQL function.
6. **Bug sweep**: do the manual QA script in section 10 on a real Android device and on web; fix everything found.
7. **Release**: set the app id/name/icon/splash, create a **release keystore** (keep it out of git; document where it lives), configure `android/key.properties`, `flutter build apk --release` (or `appbundle`), smoke-test the APK on a device. Update `README.md` status and `PLAN.md`.
8. Final docs pass: README, this guide's status table, ASSUMPTIONS.

---

## 10. Manual QA script (do this first, and again before release)

Use two browser profiles/devices so you can watch realtime work.
1. Admin approves `candidate@`, `org@`, `business@` if they are pending.
2. `candidate@`: Set my spot (tap map, add private address). Create a request with a photo. See it in "My requests".
3. `donor@`: open the feed - request visible; open it - no exact address, no phone. Nearby map shows pins.
4. `business@`: set branch spot, publish surplus (try without the food-safety tick: must be blocked). Open the request, make an offer attached to the listing.
5. `candidate@`: request shows "Offered" live; accept the offer; the listing disappears from the surplus feed.
6. `business@`: "Out for delivery". `candidate@`: "Mark received", then "Mark distributed" (camera/gallery proof photo required), then "Close". Timeline shows every step with the proof image.
7. Try illegal things: a donor cancelling someone's request, a provider accepting an offer, a 6th request in 24 h, an expired listing offer. All must be rejected with friendly messages.
8. Switch language to Urdu (top-right) on each screen.

---

## 11. Testing guide

| Kind | Where | How |
|---|---|---|
| Domain/use-case unit tests | `test/features/<feature>/` | mocktail `Mock<Repository>`; `registerFallbackValue` for custom types used with `any()` |
| Widget tests | same | wrap in `ProviderScope(overrides: [...], retry: (_, _) => null)` + `MaterialApp` with the l10n delegates; override `sessionProvider`, repositories, `sectorsProvider`; use `pumpAndSettle` only when no infinite animations/retries |
| Route guard | `test/core/route_guard_test.dart` | pure function tests - update when you add role routes |
| Database rules | `supabase/tests/10_rules.sql` via `bash supabase/tests/run.sh` | impersonates users with `set role authenticated` + JWT claim; add a `PASS`/`FAIL` check for every new rule, including **negative** cases (what must be forbidden) |

Shared fakes are in `test/support/fakes.dart`. Request and surplus fixtures: `test/features/requests/request_usecases_test.dart`.

---

## 12. Troubleshooting (real problems we hit)

| Symptom | Cause / fix |
|---|---|
| `type "user_role" already exists` | `setup_all.sql` run on a non-empty DB. Run `reset.sql`, then `setup_all.sql`; or run only the new migration. |
| `role "anon" already exists` | Someone ran `supabase/tests/00_supabase_stub.sql` on Supabase. Test files are Docker-only. |
| `relation "sectors" does not exist` | `seed.sql` was run alone. Run `setup_all.sql` instead. |
| `permission denied for table ...` in DB tests | missing default grants in the stub; see `supabase/tests/00_supabase_stub.sql`. |
| Flutter: `AppLocalizations.of(context)` nullable | `l10n.yaml` has `nullable-getter: false`; keep it. |
| `intl` version conflict | `intl` must stay `^0.20.2` (pinned by `flutter_localizations`). |
| Test hangs on `pumpAndSettle` | failed providers auto-retry; pass `retry: (_, _) => null` to `ProviderScope`. |
| `flutter` not found in your shell | add Flutter's `bin` folder to PATH. |
| Realtime does not update | check Database -> Publications -> `supabase_realtime` contains the table; add it with `alter publication supabase_realtime add table ...` in a migration. |
| Signed-in user stuck on "waiting for approval" | approve the profile as admin (`admin_set_verification`) or via SQL. |
| Phone OTP fails | needs an SMS provider configured in Supabase Auth. |
| Empty feature folders missing after clone | git does not store empty folders; create them as needed. |

---

## 13. Security checklist (review before release)

- `.env`, keystores, service-account JSON, `google-services.json` handling: only the anon key is in the app; the `service_role` key lives only in Edge Function secrets.
- Every new table has RLS enabled and explicit policies; every new RPC is `security definer` with `set search_path = public, extensions`, checks `auth.uid()`, role, `is_verified_user`, and has a DB test for the negative case.
- Views that read RLS-protected tables use `security_invoker = true`.
- No exact locations, phone numbers or addresses in public tables or logs.
- Demo accounts (`Demo@1234`) and the seed must **not** exist in a production project: run only the migrations, create a real admin by promoting a real account.
- Storage policies only let users write to their own folder.

---

## 14. Handover checklist for the new developer

- [ ] Clone, create your own Supabase project, run `setup_all.sql`, fill `.env`, `flutter run`.
- [ ] `flutter analyze` clean, `flutter test` green, `bash supabase/tests/run.sh` green.
- [ ] Do the manual QA script (section 10) and write down bugs; fix the blocking ones first.
- [ ] Phase 5.1 donor offers -> 5.2 notifications (in-app, then push) -> 5.3 admin dashboard; one commit per sub-feature or one `Phase 5` commit, tests included.
- [ ] Phase 6 items (section 9).
- [ ] Keep `PLAN.md`, `README.md` status and this guide's table up to date as you finish things.
