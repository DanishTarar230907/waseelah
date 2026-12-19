-- Waseelah RESET: removes everything the Waseelah setup created so that setup_all.sql can be run again from scratch.
-- DELETES ALL WASEELAH DATA (requests, offers, profiles, demo users). Keeps PostGIS and Supabase's own objects.
-- Run this, then run setup_all.sql.

-- 1. signup trigger and scheduled job
drop trigger if exists on_auth_user_created on auth.users;
do $$ begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.unschedule('waseelah-expire-stale');
  end if;
exception when others then null;
end $$;

-- 2. views, then tables (policies, indexes, triggers go with them)
drop view if exists surplus_listings_view, candidate_directory, requests_feed, sectors_geo cascade;
drop table if exists _demo;
drop table if exists reports, device_tokens, notifications, donation_offers, delivery_events, offers,
  surplus_listings, request_private, requests, provider_profiles, candidate_profiles, private_contacts,
  profiles, sectors cascade;

-- 3. functions (only ours - PostGIS functions live in the same schema and must stay)
do $$
declare f record;
begin
  for f in
    select p.oid::regprocedure as sig
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.proname = any (array[
      'touch_updated_at', 'coarse_point', 'is_admin', 'is_verified_user', 'role_of', '_notify', 'handle_new_user',
      'request_transition_allowed', '_apply_transition', 'create_request', 'advance_request', 'make_offer', 'accept_offer',
      'withdraw_offer', 'create_donation_offer', 'respond_donation_offer', 'admin_set_verification', 'admin_set_banned',
      'admin_stats', 'candidate_stats', 'expire_stale', 'suggest_sector', 'nearby_candidates', 'nearby_requests',
      'nearby_providers', 'can_see_contact', 'can_see_request_private'])
  loop
    execute 'drop function if exists ' || f.sig || ' cascade';
  end loop;
end $$;

-- 3b. storage policies created by 0005 (buckets themselves are kept: Supabase forbids deleting them with SQL, and 0005 reuses them)
drop policy if exists "waseelah upload own folder" on storage.objects;
drop policy if exists "waseelah read signed-in" on storage.objects;
drop policy if exists "waseelah delete own" on storage.objects;

-- 4. demo accounts (identities are removed with the user)
delete from auth.users where email like '%@waseelah.test';

-- 5. enum types
drop type if exists user_role, verification_status, request_type, request_status, provider_type, urgency,
  offer_status, donation_mode, donation_status, report_target, report_status cascade;
