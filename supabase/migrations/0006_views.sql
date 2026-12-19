-- Waseelah 0006: read views that expose plain lat/lng (PostgREST would otherwise return hex EWKB for geography columns).
-- security_invoker => the caller's RLS applies, exactly as on the base tables.
create view sectors_geo with (security_invoker = true) as
  select id, code, name, st_y(centre::geometry) as lat, st_x(centre::geometry) as lng from sectors;

create view requests_feed with (security_invoker = true) as
  select r.id, r.candidate_id, r.sector_id, s.code as sector_code, p.full_name as candidate_name,
         (p.verification = 'approved') as candidate_verified,
         r.type, r.title, r.quantity, r.note, r.photo_path, r.urgency, r.status, r.expires_at, r.created_at, r.updated_at,
         st_y(r.location::geometry) as lat, st_x(r.location::geometry) as lng
  from requests r join sectors s on s.id = r.sector_id join profiles p on p.id = r.candidate_id;

create view candidate_directory with (security_invoker = true) as
  select cp.user_id, p.full_name, cp.sector_id, s.code as sector_code, cp.bio, (p.verification = 'approved') as verified,
         st_y(cp.location::geometry) as lat, st_x(cp.location::geometry) as lng
  from candidate_profiles cp join profiles p on p.id = cp.user_id join sectors s on s.id = cp.sector_id
  where not p.is_banned;

create view surplus_listings_view with (security_invoker = true) as
  select l.id, l.provider_id, pp.org_name, pp.provider_type, l.product_name, l.quantity, l.unit, l.expires_at, l.photo_path,
         l.branch_address, l.is_active, l.created_at, st_y(l.location::geometry) as lat, st_x(l.location::geometry) as lng
  from surplus_listings l join provider_profiles pp on pp.user_id = l.provider_id;

grant select on sectors_geo to anon, authenticated;
grant select on requests_feed, candidate_directory, surplus_listings_view to authenticated;
