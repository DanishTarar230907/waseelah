-- Waseelah 0003: helpers, signup trigger, atomic business rules (RPC), geo queries

create or replace function touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;
create trigger profiles_touch before update on profiles for each row execute function touch_updated_at();
create trigger requests_touch before update on requests for each row execute function touch_updated_at();
create trigger donation_offers_touch before update on donation_offers for each row execute function touch_updated_at();

-- Coarse position (~200 m grid) that is safe to show publicly.
create or replace function coarse_point(g geography) returns geography language sql immutable as $$
  select st_snaptogrid(g::geometry, 0.002)::geography
$$;

create or replace function is_admin() returns boolean language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from profiles where id = auth.uid() and role = 'admin' and not is_banned)
$$;

create or replace function is_verified_user(uid uuid) returns boolean language sql stable security definer set search_path = public, extensions as $$
  select exists (select 1 from profiles where id = uid and verification = 'approved' and not is_banned)
$$;

create or replace function role_of(uid uuid) returns user_role language sql stable security definer set search_path = public, extensions as $$
  select role from profiles where id = uid
$$;

create or replace function _notify(p_user uuid, p_title text, p_body text, p_data jsonb default '{}'::jsonb)
returns void language sql security definer set search_path = public, extensions as $$
  insert into notifications (user_id, title, body, data) values (p_user, p_title, p_body, p_data)
$$;

-- ---------------------------------------------------------------- signup
-- Profile (and role-specific rows) are created from the sign-up metadata. The role "admin" can never be self-assigned.
create or replace function handle_new_user() returns trigger language plpgsql security definer set search_path = public, extensions as $$
declare
  meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  r user_role := 'donor';
  v_sector uuid;
begin
  begin r := (meta ->> 'role')::user_role; exception when others then r := 'donor'; end;
  if r = 'admin' then r := 'donor'; end if;
  begin v_sector := nullif(meta ->> 'sector_id', '')::uuid; exception when others then v_sector := null; end;

  insert into profiles (id, full_name, role, verification, sector_id)
  values (new.id, coalesce(meta ->> 'full_name', ''), r,
          case when r = 'donor' then 'approved'::verification_status else 'pending'::verification_status end, v_sector);
  insert into private_contacts (user_id, phone)
  values (new.id, nullif(coalesce(new.phone, meta ->> 'phone', ''), ''));

  if r = 'candidate' and v_sector is not null then
    insert into candidate_profiles (user_id, sector_id, bio) values (new.id, v_sector, coalesce(meta ->> 'bio', ''));
  elsif r in ('organization', 'business') then
    insert into provider_profiles (user_id, provider_type, org_name)
    values (new.id,
            coalesce(nullif(meta ->> 'provider_type', '')::provider_type, case when r = 'business' then 'bakery'::provider_type else 'ngo'::provider_type end),
            coalesce(nullif(meta ->> 'org_name', ''), coalesce(nullif(meta ->> 'full_name', ''), 'Provider')));
  end if;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function handle_new_user();

-- ---------------------------------------------------------------- state machine (mirrors lib/features/requests/domain)
create or replace function request_transition_allowed(f request_status, t request_status) returns boolean
language sql immutable as $$
  select t::text = any (case f
    when 'open'             then array['offered', 'cancelled', 'expired']
    when 'offered'          then array['open', 'accepted', 'cancelled', 'expired']
    when 'accepted'         then array['out_for_delivery', 'cancelled']
    when 'out_for_delivery' then array['received']
    when 'received'         then array['distributed']
    when 'distributed'      then array['closed']
    else array[]::text[] end)
$$;

create or replace function _apply_transition(p_request uuid, p_to request_status, p_actor uuid, p_proof text, p_note text)
returns requests language plpgsql security definer set search_path = public, extensions as $$
declare r requests; old_status request_status;
begin
  select * into r from requests where id = p_request for update;
  if not found then raise exception 'request_not_found' using errcode = 'P0002'; end if;
  old_status := r.status;
  if not request_transition_allowed(old_status, p_to) then
    raise exception 'invalid_transition: % -> %', old_status, p_to using errcode = 'P0001';
  end if;
  update requests set status = p_to where id = p_request returning * into r;
  insert into delivery_events (request_id, from_status, to_status, actor_id, proof_path, note)
  values (p_request, old_status, p_to, p_actor, p_proof, coalesce(p_note, ''));
  return r;
end $$;

-- ---------------------------------------------------------------- requests
create or replace function create_request(
  p_type request_type, p_title text, p_quantity int, p_note text, p_urgency urgency,
  p_lat float8, p_lng float8, p_address_hint text, p_photo_path text)
returns requests language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); v_sector uuid; r requests; pt geography;
begin
  if uid is null or role_of(uid) <> 'candidate' then raise exception 'forbidden: only candidates create requests' using errcode = '42501'; end if;
  if not is_verified_user(uid) then raise exception 'not_verified' using errcode = '42501'; end if;
  if (select count(*) from requests where candidate_id = uid and created_at > now() - interval '24 hours') >= 5 then
    raise exception 'rate_limited: at most 5 requests per 24 hours' using errcode = 'P0001';
  end if;
  select sector_id into v_sector from candidate_profiles where user_id = uid;
  if v_sector is null then raise exception 'no_sector' using errcode = 'P0001'; end if;
  pt := st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography;
  insert into requests (candidate_id, sector_id, type, title, quantity, note, urgency, photo_path, location)
  values (uid, v_sector, p_type, trim(p_title), p_quantity, coalesce(p_note, ''), p_urgency, p_photo_path, coarse_point(pt))
  returning * into r;
  insert into request_private (request_id, exact_location, address_hint) values (r.id, pt, coalesce(p_address_hint, ''));
  insert into delivery_events (request_id, from_status, to_status, actor_id) values (r.id, null, 'open', uid);
  return r;
end $$;

-- Candidate / provider / admin driven transitions (accepting an offer has its own function).
create or replace function advance_request(p_request uuid, p_to request_status, p_proof text default null, p_note text default null)
returns requests language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); r requests; v_provider uuid;
begin
  if uid is null or not is_verified_user(uid) then raise exception 'forbidden' using errcode = '42501'; end if;
  select * into r from requests where id = p_request;
  if not found then raise exception 'request_not_found' using errcode = 'P0002'; end if;
  select provider_id into v_provider from offers where request_id = p_request and status = 'accepted';

  case p_to
    when 'out_for_delivery' then
      if v_provider is distinct from uid then raise exception 'forbidden: only the accepted provider can dispatch' using errcode = '42501'; end if;
    when 'received', 'closed', 'cancelled' then
      if r.candidate_id <> uid and not is_admin() then raise exception 'forbidden: only the requesting candidate' using errcode = '42501'; end if;
    when 'distributed' then
      if r.candidate_id <> uid then raise exception 'forbidden: only the requesting candidate' using errcode = '42501'; end if;
      if coalesce(trim(p_proof), '') = '' then raise exception 'proof_required: a proof photo is needed to mark distribution' using errcode = 'P0001'; end if;
    when 'expired' then
      if not is_admin() then raise exception 'forbidden' using errcode = '42501'; end if;
    else
      raise exception 'invalid_transition: use make_offer / accept_offer for %', p_to using errcode = 'P0001';
  end case;

  r := _apply_transition(p_request, p_to, uid, p_proof, p_note);
  if p_to = 'out_for_delivery' then perform _notify(r.candidate_id, 'Delivery on the way', r.title, jsonb_build_object('request_id', r.id)); end if;
  if p_to = 'received' and v_provider is not null then perform _notify(v_provider, 'Delivery received', r.title, jsonb_build_object('request_id', r.id)); end if;
  if p_to = 'cancelled' then
    update offers set status = 'withdrawn' where request_id = p_request and status in ('pending', 'accepted');
  end if;
  return r;
end $$;

-- ---------------------------------------------------------------- offers
create or replace function make_offer(p_request uuid, p_message text, p_eta timestamptz default null, p_listing uuid default null)
returns offers language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); r requests; o offers;
begin
  if uid is null or role_of(uid) not in ('organization', 'business') then raise exception 'forbidden: only providers make offers' using errcode = '42501'; end if;
  if not is_verified_user(uid) then raise exception 'not_verified' using errcode = '42501'; end if;
  select * into r from requests where id = p_request for update;
  if not found then raise exception 'request_not_found' using errcode = 'P0002'; end if;
  if r.status not in ('open', 'offered') then raise exception 'invalid_transition: request is %', r.status using errcode = 'P0001'; end if;
  if p_listing is not null and not exists (select 1 from surplus_listings where id = p_listing and provider_id = uid and is_active and expires_at > now()) then
    raise exception 'listing_unavailable' using errcode = 'P0001';
  end if;
  insert into offers (request_id, provider_id, message, eta, listing_id) values (p_request, uid, coalesce(p_message, ''), p_eta, p_listing)
  on conflict (request_id, provider_id) do update set message = excluded.message, eta = excluded.eta, listing_id = excluded.listing_id, status = 'pending'
  returning * into o;
  if r.status = 'open' then perform _apply_transition(p_request, 'offered', uid, null, 'First offer received'); end if;
  perform _notify(r.candidate_id, 'New offer on your request', r.title, jsonb_build_object('request_id', r.id, 'offer_id', o.id));
  return o;
end $$;

create or replace function accept_offer(p_offer uuid) returns requests language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); o offers; r requests;
begin
  select * into o from offers where id = p_offer for update;
  if not found then raise exception 'offer_not_found' using errcode = 'P0002'; end if;
  select * into r from requests where id = o.request_id for update;
  if r.candidate_id <> uid then raise exception 'forbidden: only the requesting candidate can accept' using errcode = '42501'; end if;
  if o.status <> 'pending' then raise exception 'invalid_transition: offer is %', o.status using errcode = 'P0001'; end if;
  update offers set status = 'accepted' where id = p_offer;
  update offers set status = 'rejected' where request_id = o.request_id and id <> p_offer and status = 'pending';
  r := _apply_transition(o.request_id, 'accepted', uid, null, 'Offer accepted');
  if o.listing_id is not null then update surplus_listings set is_active = false where id = o.listing_id; end if;
  perform _notify(o.provider_id, 'Your offer was accepted', r.title, jsonb_build_object('request_id', r.id));
  return r;
end $$;

create or replace function withdraw_offer(p_offer uuid) returns offers language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); o offers; r requests;
begin
  select * into o from offers where id = p_offer for update;
  if not found or o.provider_id <> uid then raise exception 'forbidden' using errcode = '42501'; end if;
  if o.status <> 'pending' then raise exception 'invalid_transition: offer is %', o.status using errcode = 'P0001'; end if;
  update offers set status = 'withdrawn' where id = p_offer returning * into o;
  select * into r from requests where id = o.request_id for update;
  if r.status = 'offered' and not exists (select 1 from offers where request_id = r.id and status = 'pending') then
    perform _apply_transition(r.id, 'open', uid, null, 'All offers withdrawn');
  end if;
  return o;
end $$;

-- ---------------------------------------------------------------- donor offers
create or replace function create_donation_offer(p_candidate uuid, p_description text, p_quantity int, p_mode donation_mode)
returns donation_offers language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); v_sector uuid; d donation_offers;
begin
  if uid is null or role_of(uid) <> 'donor' or not is_verified_user(uid) then raise exception 'forbidden' using errcode = '42501'; end if;
  select cp.sector_id into v_sector from candidate_profiles cp join profiles p on p.id = cp.user_id
   where cp.user_id = p_candidate and p.verification = 'approved' and not p.is_banned;
  if v_sector is null then raise exception 'candidate_unavailable' using errcode = 'P0001'; end if;
  insert into donation_offers (donor_id, candidate_id, sector_id, description, quantity, mode)
  values (uid, p_candidate, v_sector, trim(p_description), p_quantity, p_mode) returning * into d;
  perform _notify(p_candidate, 'New donation offer', d.description, jsonb_build_object('donation_offer_id', d.id));
  return d;
end $$;

create or replace function respond_donation_offer(p_id uuid, p_to donation_status) returns donation_offers
language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); d donation_offers;
begin
  select * into d from donation_offers where id = p_id for update;
  if not found then raise exception 'offer_not_found' using errcode = 'P0002'; end if;
  if p_to in ('accepted', 'declined', 'completed') and d.candidate_id <> uid then raise exception 'forbidden' using errcode = '42501'; end if;
  if p_to = 'cancelled' and d.donor_id <> uid then raise exception 'forbidden' using errcode = '42501'; end if;
  if not (
       (d.status = 'pending'  and p_to in ('accepted', 'declined', 'cancelled'))
    or (d.status = 'accepted' and p_to in ('completed', 'cancelled'))) then
    raise exception 'invalid_transition: % -> %', d.status, p_to using errcode = 'P0001';
  end if;
  update donation_offers set status = p_to where id = p_id returning * into d;
  perform _notify(d.donor_id, 'Your donation offer was ' || p_to::text, d.description, jsonb_build_object('donation_offer_id', d.id));
  return d;
end $$;

-- ---------------------------------------------------------------- admin
create or replace function admin_set_verification(p_user uuid, p_status verification_status) returns profiles
language plpgsql security definer set search_path = public, extensions as $$
declare p profiles;
begin
  if not is_admin() then raise exception 'forbidden' using errcode = '42501'; end if;
  update profiles set verification = p_status where id = p_user returning * into p;
  perform _notify(p_user, 'Account ' || p_status::text, 'An administrator reviewed your account.', '{}'::jsonb);
  return p;
end $$;

create or replace function admin_set_banned(p_user uuid, p_banned boolean) returns profiles
language plpgsql security definer set search_path = public, extensions as $$
declare p profiles;
begin
  if not is_admin() then raise exception 'forbidden' using errcode = '42501'; end if;
  update profiles set is_banned = p_banned where id = p_user and role <> 'admin' returning * into p;
  return p;
end $$;

create or replace function admin_stats() returns jsonb language plpgsql stable security definer set search_path = public, extensions as $$
begin
  if not is_admin() then raise exception 'forbidden' using errcode = '42501'; end if;
  return jsonb_build_object(
    'pending_verifications', (select count(*) from profiles where verification = 'pending'),
    'open_requests',        (select count(*) from requests where status in ('open', 'offered', 'accepted', 'out_for_delivery', 'received')),
    'distributed_requests', (select count(*) from requests where status in ('distributed', 'closed')),
    'people_served',        (select coalesce(sum(quantity), 0) from requests where status in ('distributed', 'closed')),
    'open_reports',         (select count(*) from reports where status = 'open'),
    'active_listings',      (select count(*) from surplus_listings where is_active and expires_at > now()));
end $$;

-- Candidate impact numbers shown on their dashboard.
create or replace function candidate_stats(p_candidate uuid default auth.uid()) returns jsonb language sql stable security definer set search_path = public, extensions as $$
  select jsonb_build_object(
    'requests_total', count(*),
    'distributed',    count(*) filter (where status in ('distributed', 'closed')),
    'people_served',  coalesce(sum(quantity) filter (where status in ('distributed', 'closed')), 0))
  from requests where candidate_id = p_candidate
$$;

-- ---------------------------------------------------------------- expiry sweep (run by pg_cron or a scheduled Edge Function)
create or replace function expire_stale() returns int language plpgsql security definer set search_path = public, extensions as $$
declare rec record; n int := 0;
begin
  for rec in select id from requests where expires_at < now() and status in ('open', 'offered') loop
    perform _apply_transition(rec.id, 'expired', null, null, 'Expired automatically');
    update offers set status = 'withdrawn' where request_id = rec.id and status = 'pending';
    n := n + 1;
  end loop;
  update surplus_listings set is_active = false where is_active and expires_at <= now();
  return n;
end $$;

do $$ begin
  if exists (select 1 from pg_extension where extname = 'pg_cron') then
    perform cron.schedule('waseelah-expire-stale', '*/10 * * * *', 'select public.expire_stale()');
  end if;
end $$;

-- ---------------------------------------------------------------- geo queries (security invoker: RLS applies)
create or replace function suggest_sector(p_lat float8, p_lng float8)
returns table (id uuid, code text, name text, distance_m float8) language sql stable as $$
  select s.id, s.code, s.name, st_distance(s.centre, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography)
  from sectors s order by s.centre <-> st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography limit 1
$$;

create or replace function nearby_candidates(p_lat float8, p_lng float8, p_radius_km float8 default 5)
returns table (user_id uuid, full_name text, sector_code text, distance_m float8, lat float8, lng float8) language sql stable as $$
  select cp.user_id, p.full_name, s.code,
         st_distance(cp.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography),
         st_y(cp.location::geometry), st_x(cp.location::geometry)
  from candidate_profiles cp
  join profiles p on p.id = cp.user_id and not p.is_banned and p.verification = 'approved'
  join sectors s on s.id = cp.sector_id
  where cp.location is not null
    and st_dwithin(cp.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography, p_radius_km * 1000)
  order by 4
$$;

create or replace function nearby_requests(p_lat float8, p_lng float8, p_radius_km float8 default 5)
returns table (id uuid, title text, type request_type, status request_status, urgency urgency, quantity int, sector_code text, distance_m float8, lat float8, lng float8)
language sql stable as $$
  select r.id, r.title, r.type, r.status, r.urgency, r.quantity, s.code,
         st_distance(r.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography),
         st_y(r.location::geometry), st_x(r.location::geometry)
  from requests r join sectors s on s.id = r.sector_id
  where r.status in ('open', 'offered', 'accepted', 'out_for_delivery')
    and st_dwithin(r.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography, p_radius_km * 1000)
  order by 8
$$;

create or replace function nearby_providers(p_lat float8, p_lng float8, p_radius_km float8 default 8)
returns table (user_id uuid, org_name text, provider_type provider_type, distance_m float8, lat float8, lng float8) language sql stable as $$
  select pp.user_id, pp.org_name, pp.provider_type,
         st_distance(pp.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography),
         st_y(pp.location::geometry), st_x(pp.location::geometry)
  from provider_profiles pp join profiles p on p.id = pp.user_id and p.verification = 'approved' and not p.is_banned
  where pp.location is not null
    and st_dwithin(pp.location, st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography, p_radius_km * 1000)
  order by 4
$$;
