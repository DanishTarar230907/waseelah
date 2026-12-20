-- Waseelah 0009 (Phase 5): donation offer view, reports RPCs, admin views.

-- Donation offers with the names of both parties (security_invoker: RLS donations_read applies).
create or replace view donation_offers_view with (security_invoker = true) as
  select d.id, d.donor_id, dp.full_name as donor_name, d.candidate_id, cp.full_name as candidate_name,
         d.sector_id, s.code as sector_code, d.description, d.quantity, d.mode, d.status, d.created_at, d.updated_at
  from donation_offers d
  join profiles dp on dp.id = d.donor_id
  join profiles cp on cp.id = d.candidate_id
  join sectors s on s.id = d.sector_id;
grant select on donation_offers_view to authenticated;

-- Reports: any signed-in user can flag something; only admins read and resolve.
create or replace function submit_report(p_type report_target, p_target uuid, p_reason text) returns reports
language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); r reports;
begin
  if uid is null then raise exception 'forbidden' using errcode = '42501'; end if;
  if length(trim(coalesce(p_reason, ''))) < 5 or length(p_reason) > 500 then
    raise exception 'invalid_report: please describe the problem (5 to 500 characters)' using errcode = 'P0001';
  end if;
  if (select count(*) from reports where reporter_id = uid and created_at > now() - interval '24 hours') >= 10 then
    raise exception 'rate_limited: at most 10 reports per 24 hours' using errcode = 'P0001';
  end if;
  insert into reports (reporter_id, target_type, target_id, reason) values (uid, p_type, p_target, trim(p_reason)) returning * into r;
  return r;
end $$;

create or replace function resolve_report(p_id uuid, p_status report_status) returns reports
language plpgsql security definer set search_path = public, extensions as $$
declare r reports;
begin
  if not is_admin() then raise exception 'forbidden' using errcode = '42501'; end if;
  if p_status = 'open' then raise exception 'invalid_transition: a report can only be reviewed or dismissed' using errcode = 'P0001'; end if;
  update reports set status = p_status where id = p_id returning * into r;
  if not found then raise exception 'report_not_found' using errcode = 'P0002'; end if;
  return r;
end $$;

-- Admin lists. The WHERE clause makes them empty for everybody else.
create or replace view admin_users_view with (security_invoker = true) as
  select p.id, p.full_name, p.role, p.verification, p.is_banned, p.created_at, s.code as sector_code, pp.org_name
  from profiles p
  left join sectors s on s.id = p.sector_id
  left join provider_profiles pp on pp.user_id = p.id
  where is_admin();
grant select on admin_users_view to authenticated;

create or replace view admin_reports_view with (security_invoker = true) as
  select r.id, r.reporter_id, rp.full_name as reporter_name, r.target_type, r.target_id, r.reason, r.status, r.created_at
  from reports r join profiles rp on rp.id = r.reporter_id;
grant select on admin_reports_view to authenticated;

-- Realtime for reports and profiles so the admin queue updates live.
do $$ begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime') then
    begin alter publication supabase_realtime add table reports, profiles; exception when duplicate_object then null; end;
  end if;
end $$;

-- A phone can be used by several people over time: registering a token moves it to the signed-in user
-- (a plain upsert would be blocked by RLS when the token still belongs to the previous user).
create or replace function register_device_token(p_token text, p_platform text default 'android') returns void
language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'forbidden' using errcode = '42501'; end if;
  if length(coalesce(p_token, '')) < 10 then raise exception 'invalid_token' using errcode = 'P0001'; end if;
  insert into device_tokens (user_id, token, platform) values (uid, p_token, coalesce(nullif(p_platform, ''), 'android'))
  on conflict (token) do update set user_id = uid, platform = excluded.platform;
end $$;
