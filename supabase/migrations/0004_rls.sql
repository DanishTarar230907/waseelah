-- Waseelah 0004: Row Level Security. Mutating business operations go through the SECURITY DEFINER functions of 0003,
-- so most tables intentionally have no insert/update/delete policy (= denied for API roles).

alter table sectors            enable row level security;
alter table profiles           enable row level security;
alter table private_contacts   enable row level security;
alter table candidate_profiles enable row level security;
alter table provider_profiles  enable row level security;
alter table requests           enable row level security;
alter table request_private    enable row level security;
alter table offers             enable row level security;
alter table surplus_listings   enable row level security;
alter table delivery_events    enable row level security;
alter table donation_offers    enable row level security;
alter table notifications      enable row level security;
alter table device_tokens      enable row level security;
alter table reports            enable row level security;

-- Two users may see each other's phone/address only after an offer between them has been accepted.
create or replace function can_see_contact(p_owner uuid) returns boolean language sql stable security definer set search_path = public, extensions as $$
  select auth.uid() = p_owner
      or is_admin()
      or exists (select 1 from offers o join requests r on r.id = o.request_id
                  where o.status = 'accepted' and r.status not in ('cancelled', 'expired')
                    and ((r.candidate_id = auth.uid() and o.provider_id = p_owner) or (o.provider_id = auth.uid() and r.candidate_id = p_owner)))
      or exists (select 1 from donation_offers d
                  where d.status in ('accepted', 'completed')
                    and ((d.candidate_id = auth.uid() and d.donor_id = p_owner) or (d.donor_id = auth.uid() and d.candidate_id = p_owner)))
$$;

create or replace function can_see_request_private(p_request uuid) returns boolean language sql stable security definer set search_path = public, extensions as $$
  select is_admin()
      or exists (select 1 from requests r where r.id = p_request and r.candidate_id = auth.uid())
      or exists (select 1 from offers o join requests r on r.id = o.request_id
                  where o.request_id = p_request and o.provider_id = auth.uid() and o.status = 'accepted' and r.status not in ('cancelled', 'expired'))
$$;

-- sectors: readable before login (registration needs them); admin manages
create policy sectors_read  on sectors for select to anon, authenticated using (true);
create policy sectors_admin on sectors for all to authenticated using (is_admin()) with check (is_admin());

-- profiles: non-sensitive columns, readable by signed-in users. Role/verification/ban can only change through admin functions.
create policy profiles_read on profiles for select to authenticated using (true);
create policy profiles_update_own on profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
revoke update on profiles from authenticated;
grant  update (full_name, avatar_url, sector_id) on profiles to authenticated;

create policy contacts_read   on private_contacts for select to authenticated using (can_see_contact(user_id));
create policy contacts_insert on private_contacts for insert to authenticated with check (user_id = auth.uid());
create policy contacts_update on private_contacts for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy candidates_read   on candidate_profiles for select to authenticated using (true);
create policy candidates_update on candidate_profiles for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke update on candidate_profiles from authenticated;
grant  update (bio, location) on candidate_profiles to authenticated;

create policy providers_read   on provider_profiles for select to authenticated using (true);
create policy providers_update on provider_profiles for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke update on provider_profiles from authenticated;
grant  update (org_name, capacity_per_day, inventory_note, location) on provider_profiles to authenticated;

-- requests: public transparent feed (coarse location only); writes only through create_request / advance_request
create policy requests_read on requests for select to authenticated using (true);
create policy request_private_read on request_private for select to authenticated using (can_see_request_private(request_id));

create policy offers_read on offers for select to authenticated using (
  status = 'accepted' or provider_id = auth.uid() or is_admin()
  or exists (select 1 from requests r where r.id = request_id and r.candidate_id = auth.uid()));

create policy listings_read on surplus_listings for select to authenticated using (
  provider_id = auth.uid() or is_admin() or (is_active and expires_at > now()));
create policy listings_insert on surplus_listings for insert to authenticated with check (
  provider_id = auth.uid() and role_of(auth.uid()) in ('organization', 'business') and is_verified_user(auth.uid()) and food_safe_confirmed);
create policy listings_update on surplus_listings for update to authenticated using (provider_id = auth.uid()) with check (provider_id = auth.uid());
create policy listings_delete on surplus_listings for delete to authenticated using (provider_id = auth.uid() or is_admin());

create policy events_read on delivery_events for select to authenticated using (true);

create policy donations_read on donation_offers for select to authenticated using (donor_id = auth.uid() or candidate_id = auth.uid() or is_admin());

create policy notifications_read   on notifications for select to authenticated using (user_id = auth.uid());
create policy notifications_update on notifications for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
revoke update on notifications from authenticated;
grant  update (read_at) on notifications to authenticated;

create policy tokens_all on device_tokens for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy reports_insert on reports for insert to authenticated with check (reporter_id = auth.uid());
create policy reports_read   on reports for select to authenticated using (reporter_id = auth.uid() or is_admin());
create policy reports_admin  on reports for update to authenticated using (is_admin()) with check (is_admin());

-- Realtime: live feeds and timelines
do $$ begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    alter publication supabase_realtime add table requests, offers, delivery_events, notifications, donation_offers;
  end if;
end $$;
