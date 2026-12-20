-- Smoke tests for RLS and the atomic business rules. Run after migrations + seed (see docs/ARCHITECTURE.md).
-- Each check prints "PASS: ..." or raises. Uses SET LOCAL role/claims to impersonate Supabase users.
\set ON_ERROR_STOP on
create or replace function pg_temp.uid_of(p_email text) returns uuid language sql security definer as $$ select id from auth.users where email = p_email $$;
create or replace function pg_temp.as_user(p_email text) returns void language plpgsql as $$
declare uid uuid;
begin
  uid := pg_temp.uid_of(p_email);
  perform set_config('request.jwt.claim.sub', uid::text, false);
  execute 'set role authenticated';
end $$;
create or replace function pg_temp.reset() returns void language plpgsql as $$
begin execute 'reset role'; perform set_config('request.jwt.claim.sub', '', false); end $$;
create or replace function pg_temp.expect_fail(p_sql text, p_contains text) returns void language plpgsql as $$
begin
  begin execute p_sql; exception when others then
    if sqlerrm like '%' || p_contains || '%' then raise notice 'PASS: rejected (%)', p_contains; return; end if;
    raise exception 'FAIL: wrong error for [%]: %', p_sql, sqlerrm;
  end;
  raise exception 'FAIL: expected failure [%] containing %', p_sql, p_contains;
end $$;

do $$
declare rid uuid; oid uuid; lid uuid; n int; ph text;
begin
  -- 1. candidate creates a request (exact location private, public location coarse)
  perform pg_temp.as_user('candidate@waseelah.test');
  select id into rid from create_request('food', 'Test meals', 5, 'n', 'normal', 33.72151, 73.05599, 'Gate 1', null);
  perform pg_temp.reset();
  if (select count(*) from request_private where request_id = rid) <> 1 then raise exception 'FAIL: private row missing'; end if;
  raise notice 'PASS: candidate created request %', rid;

  -- 2. donor cannot read the exact location, nor phone numbers of candidates
  perform pg_temp.as_user('donor@waseelah.test');
  select count(*) into n from request_private where request_id = rid;
  if n <> 0 then raise exception 'FAIL: donor can read request_private'; end if;
  select count(*) into n from private_contacts where user_id = pg_temp.uid_of('candidate@waseelah.test');
  if n <> 0 then raise exception 'FAIL: donor can read candidate phone'; end if;
  select count(*) into n from requests where id = rid;  -- but the public feed is visible
  if n <> 1 then raise exception 'FAIL: donor cannot see public feed'; end if;
  raise notice 'PASS: donor sees feed but no private data';

  -- 3. nobody can promote themselves or write requests directly
  perform pg_temp.expect_fail($q$update profiles set role = 'admin' where id = auth.uid()$q$, 'permission denied');
  perform pg_temp.expect_fail($q$update profiles set verification = 'approved' where id = auth.uid()$q$, 'permission denied');
  perform pg_temp.expect_fail($q$insert into requests (candidate_id, sector_id, type, title, quantity, location) select auth.uid(), id, 'food', 'x', 1, centre from sectors limit 1$q$, 'row-level security');
  perform pg_temp.expect_fail($q$select create_request('food','x',1,'','normal',33.7,73.0,'',null)$q$, 'only candidates');
  perform pg_temp.reset();

  -- 4. provider offers: request becomes offered; donor cannot offer; candidate accepts; wrong actors rejected
  perform pg_temp.as_user('donor@waseelah.test');
  perform pg_temp.expect_fail(format($q$select make_offer(%L, 'hi')$q$, rid), 'only providers');
  perform pg_temp.as_user('org@waseelah.test');
  select id into oid from make_offer(rid, 'We will deliver');
  perform pg_temp.reset();
  if (select status from requests where id = rid) <> 'offered' then raise exception 'FAIL: expected offered'; end if;
  perform pg_temp.as_user('org@waseelah.test');
  perform pg_temp.expect_fail(format($q$select accept_offer(%L)$q$, oid), 'only the requesting candidate');
  perform pg_temp.expect_fail(format($q$select advance_request(%L, 'distributed', 'p.jpg')$q$, rid), 'only the requesting candidate');
  perform pg_temp.as_user('candidate@waseelah.test');
  perform accept_offer(oid);
  perform pg_temp.reset();
  if (select status from requests where id = rid) <> 'accepted' then raise exception 'FAIL: expected accepted'; end if;
  raise notice 'PASS: offer + accept';

  -- 5. after acceptance the provider (and only them) may see the exact location and the candidate phone
  perform pg_temp.as_user('org@waseelah.test');
  select count(*) into n from request_private where request_id = rid;
  if n <> 1 then raise exception 'FAIL: accepted provider cannot see address'; end if;
  select count(*) into n from private_contacts where user_id = pg_temp.uid_of('candidate@waseelah.test');
  if n <> 1 then raise exception 'FAIL: accepted provider cannot see candidate phone'; end if;
  perform pg_temp.as_user('business@waseelah.test');
  select count(*) into n from request_private where request_id = rid;
  if n <> 0 then raise exception 'FAIL: unrelated provider sees address'; end if;
  raise notice 'PASS: contacts revealed only to the accepted counterpart';

  -- 6. lifecycle: invalid jumps are rejected, proof is mandatory
  perform pg_temp.as_user('candidate@waseelah.test');
  perform pg_temp.expect_fail(format($q$select advance_request(%L, 'received')$q$, rid), 'invalid_transition');
  perform pg_temp.as_user('org@waseelah.test');
  perform advance_request(rid, 'out_for_delivery');
  perform pg_temp.as_user('candidate@waseelah.test');
  perform advance_request(rid, 'received');
  perform pg_temp.expect_fail(format($q$select advance_request(%L, 'distributed')$q$, rid), 'proof_required');
  perform advance_request(rid, 'distributed', 'cand/proof.jpg');
  perform advance_request(rid, 'closed');
  perform pg_temp.expect_fail(format($q$select advance_request(%L, 'cancelled')$q$, rid), 'invalid_transition');
  perform pg_temp.reset();
  select count(*) into n from delivery_events where request_id = rid;
  if n <> 7 then raise exception 'FAIL: expected 7 timeline events, got %', n; end if;
  raise notice 'PASS: full lifecycle, proof required, terminal state, % timeline events', n;

  -- 7. rate limit: 5 requests per 24h (one already created + seed ones count)
  perform pg_temp.as_user('candidate@waseelah.test');
  perform pg_temp.expect_fail($q$select create_request('food','a',1,'','normal',33.72,73.05,'',null); select create_request('food','b',1,'','normal',33.72,73.05,'',null); select create_request('food','c',1,'','normal',33.72,73.05,'',null); select create_request('food','d',1,'','normal',33.72,73.05,'',null);$q$, 'rate_limited');
  perform pg_temp.reset();

  -- 8. unverified providers cannot respond
  update profiles set verification = 'pending' where id = (select id from auth.users where email = 'business@waseelah.test');
  perform pg_temp.as_user('business@waseelah.test');
  perform pg_temp.expect_fail($q$select make_offer((select id from requests where status = 'open' limit 1), 'x')$q$, 'not_verified');
  perform pg_temp.reset();
  update profiles set verification = 'approved' where id = (select id from auth.users where email = 'business@waseelah.test');

  -- 9. admin-only functions
  perform pg_temp.as_user('donor@waseelah.test');
  perform pg_temp.expect_fail($q$select admin_stats()$q$, 'forbidden');
  perform pg_temp.as_user('admin@waseelah.test');
  perform admin_stats();
  perform pg_temp.reset();
  -- 10. locations: published point is coarse, exact point stays private, direct writes are refused, nearby search works
  perform pg_temp.as_user('candidate@waseelah.test');
  perform set_candidate_location(33.72151, 73.05599, 'House 12');
  perform pg_temp.expect_fail($q$update candidate_profiles set location = null where user_id = auth.uid()$q$, 'permission denied');
  perform pg_temp.expect_fail($q$select set_candidate_location(95, 10, '')$q$, 'invalid_location');
  perform pg_temp.as_user('donor@waseelah.test');
  perform pg_temp.expect_fail($q$select set_candidate_location(33.7, 73.0, '')$q$, 'only candidates');
  select count(*) into n from nearby_candidates(33.7215, 73.0560, 3);
  if n < 1 then raise exception 'FAIL: nearby_candidates found nobody near F-7'; end if;
  select count(*) into n from nearby_candidates(33.5000, 72.5000, 3);
  if n <> 0 then raise exception 'FAIL: nearby_candidates returned far-away people'; end if;
  perform pg_temp.reset();
  if (select st_x(location::geometry) from candidate_profiles where user_id = pg_temp.uid_of('candidate@waseelah.test')) = 73.05599 then
    raise exception 'FAIL: published location is not coarse';
  end if;
  perform pg_temp.as_user('org@waseelah.test');
  perform set_provider_location(33.7140, 73.0390, 'Soup kitchen, F-8');
  select count(*) into n from nearby_providers(33.7140, 73.0390, 2);
  if n < 1 then raise exception 'FAIL: nearby_providers found nobody'; end if;
  perform pg_temp.reset();
  raise notice 'PASS: locations are coarse in public, exact in private, nearby RPCs work';

  -- 11. offers and surplus listings
  perform pg_temp.as_user('business@waseelah.test');
  perform set_provider_location(33.7190, 73.0210, 'Branch, F-6');
  perform pg_temp.expect_fail($q$select create_surplus_listing('Bread', 10, 'loaves', now() + interval '3 hours', null, '', false)$q$, 'food_safety');
  perform pg_temp.expect_fail($q$select create_surplus_listing('Bread', 10, 'loaves', now() - interval '1 hour', null, '', true)$q$, 'invalid_listing');
  perform pg_temp.expect_fail($q$select create_surplus_listing('Bread', 0, 'loaves', now() + interval '3 hours', null, '', true)$q$, 'invalid_listing');
  select id into lid from create_surplus_listing('Bread', 10, 'loaves', now() + interval '3 hours', null, 'F-6 branch', true);
  select count(*) into n from surplus_listings_view where id = lid;
  if n <> 1 then raise exception 'FAIL: provider cannot see own listing'; end if;
  perform pg_temp.as_user('candidate@waseelah.test');
  perform pg_temp.expect_fail($q$select create_surplus_listing('Bread', 1, 'x', now() + interval '3 hours', null, '', true)$q$, 'only providers');
  perform pg_temp.as_user('donor@waseelah.test');
  select count(*) into n from surplus_listings_view where id = lid;
  if n <> 1 then raise exception 'FAIL: donor cannot see active listing'; end if;
  perform pg_temp.reset();
  raise notice 'PASS: surplus listings rules';

  select id into rid from requests where title like 'Meals for 6%' and status = 'open';
  if rid is null then raise exception 'FAIL: demo open request missing'; end if;
  -- offer using the listing, candidate accepts, listing is taken off the shelf, only the accepted provider can dispatch
  perform pg_temp.as_user('business@waseelah.test');
  select id into oid from make_offer(rid, 'We can bring bread', now() + interval '2 hours', lid);
  select count(*) into n from offers_view where id = oid and request_id = rid;
  if n <> 1 then raise exception 'FAIL: offers_view row missing'; end if;
  perform pg_temp.as_user('org@waseelah.test');
  select count(*) into n from offers_view where id = oid;
  if n <> 0 then raise exception 'FAIL: other provider can read a pending offer'; end if;
  perform pg_temp.as_user('candidate@waseelah.test');
  select count(*) into n from offers_view where id = oid;
  if n <> 1 then raise exception 'FAIL: candidate cannot read offers on own request'; end if;
  perform accept_offer(oid);
  perform pg_temp.reset();
  if (select is_active from surplus_listings where id = lid) then raise exception 'FAIL: listing still active after accept'; end if;
  perform pg_temp.as_user('org@waseelah.test');
  perform pg_temp.expect_fail(format($q$select advance_request(%L, 'out_for_delivery')$q$, rid), 'only the accepted provider');
  perform pg_temp.as_user('business@waseelah.test');
  perform advance_request(rid, 'out_for_delivery');
  perform pg_temp.reset();
  raise notice 'PASS: offer -> accept -> dispatch flow';

  -- 12. phase 5: donation offers, reports, admin views
  perform pg_temp.as_user('donor@waseelah.test');
  select id into oid from create_donation_offer(pg_temp.uid_of('candidate@waseelah.test'), 'Two bags of rice', 2, 'pickup');
  select count(*) into n from donation_offers_view where id = oid and candidate_name <> '' and donor_name <> '';
  if n <> 1 then raise exception 'FAIL: donation_offers_view missing'; end if;
  perform pg_temp.expect_fail(format($q$select respond_donation_offer(%L, 'accepted')$q$, oid), 'forbidden');
  perform pg_temp.as_user('business@waseelah.test');
  select count(*) into n from donation_offers_view where id = oid;
  if n <> 0 then raise exception 'FAIL: stranger can read a donation offer'; end if;
  perform pg_temp.as_user('candidate@waseelah.test');
  perform respond_donation_offer(oid, 'accepted');
  perform pg_temp.expect_fail(format($q$select respond_donation_offer(%L, 'pending')$q$, oid), 'invalid_transition');
  perform respond_donation_offer(oid, 'completed');
  perform pg_temp.reset();
  raise notice 'PASS: donation offer flow';

  perform pg_temp.as_user('donor@waseelah.test');
  perform pg_temp.expect_fail($q$select submit_report('request', gen_random_uuid(), 'bad')$q$, 'invalid_report');
  perform submit_report('listing', lid, 'Food looked spoiled at pickup');
  select count(*) into n from admin_users_view;
  if n <> 0 then raise exception 'FAIL: non-admin can read admin_users_view'; end if;
  select count(*) into n from admin_reports_view;
  if n <> 1 then raise exception 'FAIL: reporter should see only their own report'; end if;
  perform pg_temp.as_user('business@waseelah.test');
  select count(*) into n from admin_reports_view;
  if n <> 0 then raise exception 'FAIL: other users can read reports'; end if;
  perform pg_temp.as_user('donor@waseelah.test');
  perform pg_temp.expect_fail($q$select resolve_report((select id from reports limit 1), 'dismissed')$q$, 'forbidden');
  perform pg_temp.as_user('admin@waseelah.test');
  select count(*) into n from admin_users_view;
  if n < 6 then raise exception 'FAIL: admin cannot list users'; end if;
  select count(*) into n from admin_reports_view where status = 'open';
  if n < 1 then raise exception 'FAIL: admin cannot see the report'; end if;
  perform resolve_report((select id from reports limit 1), 'reviewed');
  perform pg_temp.expect_fail($q$select resolve_report((select id from reports limit 1), 'open')$q$, 'invalid_transition');
  perform admin_set_verification(pg_temp.uid_of('candidate2@waseelah.test'), 'rejected');
  perform admin_set_verification(pg_temp.uid_of('candidate2@waseelah.test'), 'approved');
  perform pg_temp.reset();
  raise notice 'PASS: reports and admin views';

  perform pg_temp.as_user('donor@waseelah.test');
  perform register_device_token('token-shared-device-1', 'android');
  perform pg_temp.as_user('candidate@waseelah.test');
  perform register_device_token('token-shared-device-1', 'android');
  select count(*) into n from device_tokens where token = 'token-shared-device-1';
  if n <> 1 then raise exception 'FAIL: candidate cannot take over the device token'; end if;
  perform pg_temp.reset();
  if (select user_id from device_tokens where token = 'token-shared-device-1') <> pg_temp.uid_of('candidate@waseelah.test') then raise exception 'FAIL: token not reassigned'; end if;
  perform pg_temp.as_user('donor@waseelah.test');
  select count(*) into n from device_tokens where token = 'token-shared-device-1';
  if n <> 0 then raise exception 'FAIL: previous user can still see the token'; end if;
  perform pg_temp.reset();
  raise notice 'PASS: device tokens follow the signed-in user';

  raise notice 'PASS: all database rule checks completed';
end $$;
