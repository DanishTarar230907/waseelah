# Waseelah architecture

## Layers
Clean Architecture, feature-first. Dependencies point inward only.

```
presentation  ->  domain  <-  data
(widgets, Riverpod,    (entities, repository         (DTO models, Supabase data sources,
 go_router)             interfaces, use cases,         repository implementations)
                        state machine)
```

* **domain** is pure Dart: no Flutter, no Supabase. One use case per user action (`SignInWithEmail`, `SignUpUser`, later `CreateRequest`, `AcceptOffer`, `MarkDistributed` ...). Use cases validate input and return `Result<T>` (`Success` / `Err(Failure)`), never throw.
* **data** converts Supabase JSON to DTOs (`*Model.fromJson/toJson`) and DTOs to entities. Every Supabase call goes through `guardCall`, the only place that knows Supabase exception types; it maps them to `Failure`s (database messages such as `invalid_transition: ...` become `InvalidTransitionFailure`).
* **presentation** widgets only render and call notifiers; no Supabase calls, no business rules.
* **core/di/composition_root.dart** is the one file that binds interfaces to concrete classes. Tests override these providers with fakes (Liskov: any implementation of a repository interface can be swapped in).

## Folder map
```
lib/
  core/        constants/ (AppConfig from .env)   errors/ (Failure hierarchy)   result/ (sealed Result)
               usecase/ (UseCase, StreamUseCase)  network/ (guardCall)          di/ (composition root)
               router/ (route_guard.dart = pure role rules, app_router.dart)    theme/  utils/  widgets/
  features/    auth  sectors  profile  candidates  requests  offers  surplus_listings
               donations  map_location  notifications  admin
                 each: domain/{entities,repositories,usecases}  data/{models,datasources,repositories}  presentation/{providers,pages,widgets}
  l10n/        app_en.arb  app_ur.arb (generated app_localizations*.dart)
supabase/      migrations/0001..0006  seed.sql  tests/ (PostGIS rule tests)  functions/ (Edge Functions, Phase 5)
```
Implemented so far: `auth`, `sectors`, `profile` (dashboard shell + `ProviderType`). The other feature folders hold the empty layer skeleton until their phase.

## Data flow (example: sign-in)
`LoginPage` -> `AuthController.signIn` -> `SignInWithEmail` use case (validates) -> `AuthRepository` (interface) -> `AuthRepositoryImpl` -> `SupabaseAuthRemoteDataSource` -> Supabase Auth. The session stream (`WatchSession`) emits the `profiles` row as an `AppProfile`; `sessionProvider` feeds the router, whose pure `resolveRedirect` function sends each role to its dashboard, holds unapproved users on `/pending`, and confines every role to its own route subtree.

## Where rules are enforced
| Rule | Enforced in |
|---|---|
| Request lifecycle Open -> Offered -> Accepted -> Out for delivery -> Received -> Distributed -> Closed (+ Cancelled / Expired) | Postgres: `request_transition_allowed` + `_apply_transition` (row locked); mirrored in the Dart domain state machine (Phase 3) |
| Proof photo required to mark distributed | `advance_request` |
| Only verified, non-banned users post / respond | `is_verified_user` in every RPC and RLS policy |
| Roles cannot be self-assigned; admin impossible at sign-up | `handle_new_user` trigger; column-level `GRANT UPDATE` on `profiles` |
| Phone / exact address hidden until offer accepted | `private_contacts`, `request_private` + `can_see_contact`, `can_see_request_private` RLS |
| Rate limit: 5 requests / candidate / 24 h | `create_request` |
| Only the requesting candidate accepts an offer; only the accepted provider dispatches | `accept_offer`, `advance_request` |

## SOLID mapping
* **S** - one use case per action; widgets render only.
* **O** - new roles/types are new enum values + a route/section (`RoleDashboardPage.sections`), not edits to guard logic.
* **L** - `AuthRepositoryImpl` and test fakes are interchangeable behind `AuthRepository` / `SessionRepository`.
* **I** - small interfaces: `AuthRepository` (prove identity) and `SessionRepository` (current session) are separate; sector, auth data sources are separate.
* **D** - presentation/domain import interfaces only; Supabase classes appear in `data/` and `composition_root.dart`.

## ERD (Postgres)
```
auth.users 1---1 profiles (role, verification, is_banned, sector_id -> sectors)
profiles   1---1 private_contacts (phone, address, exact_location)         RLS: owner, admin, accepted counterpart
profiles   1---0..1 candidate_profiles (sector_id -> sectors, coarse location)
profiles   1---0..1 provider_profiles (provider_type, org_name, capacity, coarse location)
sectors    1---* candidate_profiles, requests, donation_offers
profiles(candidate) 1---* requests (type, quantity, urgency, status, coarse location, expires_at)
requests   1---1 request_private (exact_location, address_hint)             RLS: candidate, accepted provider, admin
requests   1---* offers (provider -> profiles, status, optional listing_id -> surplus_listings)   unique(request, provider)
requests   1---* delivery_events (from_status, to_status, actor, proof_path)   = the timeline
profiles(provider) 1---* surplus_listings (product, quantity, expires_at, food_safe_confirmed, is_active)
profiles(donor) 1---* donation_offers *---1 profiles(candidate)
profiles   1---* notifications, device_tokens, reports(reporter)
```
Enums: `user_role`, `verification_status`, `request_type`, `request_status`, `provider_type`, `urgency`, `offer_status`, `donation_mode`, `donation_status`, `report_target`, `report_status`.

Geo: PostGIS `geography(point,4326)` columns with GiST indexes; RPCs `suggest_sector`, `nearby_candidates`, `nearby_requests`, `nearby_providers` return distance in metres. Read views (`0006`) expose plain `lat/lng` for the client.

## Testing
* `flutter test` - use-case tests with mocktail fakes, router-guard rules for every role, repository cache fallback, login widget tests (validation, success path, error + recovered button).
* `bash supabase/tests/run.sh` - applies all migrations and the seed to a throw-away PostGIS container and runs 19 checks: RLS privacy, no privilege escalation, full lifecycle with proof requirement, invalid transitions, rate limit, unverified providers, admin-only functions.
