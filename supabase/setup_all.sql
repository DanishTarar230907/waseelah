-- Waseelah: complete backend setup (migrations + seed). Paste into the Supabase SQL editor and run ONCE.

-- ======== supabase/migrations/0001_extensions_enums.sql ========
-- Waseelah 0001: extensions and enums
create extension if not exists postgis;
create extension if not exists pgcrypto;

create type user_role           as enum ('donor', 'candidate', 'organization', 'business', 'admin');
create type verification_status as enum ('pending', 'approved', 'rejected');
create type request_type        as enum ('food', 'clothes', 'ration');
create type request_status      as enum ('open', 'offered', 'accepted', 'out_for_delivery', 'received', 'distributed', 'closed', 'cancelled', 'expired');
create type provider_type       as enum ('ngo', 'trust', 'soup_kitchen', 'bakery', 'mart', 'food_chain', 'hotel', 'other');
create type urgency             as enum ('low', 'normal', 'high', 'critical');
create type offer_status        as enum ('pending', 'accepted', 'rejected', 'withdrawn');
create type donation_mode       as enum ('pickup', 'dropoff');
create type donation_status     as enum ('pending', 'accepted', 'declined', 'completed', 'cancelled');
create type report_target       as enum ('request', 'candidate', 'provider', 'listing');
create type report_status       as enum ('open', 'reviewed', 'dismissed');

-- ======== supabase/migrations/0002_tables.sql ========
-- Waseelah 0002: tables. Sensitive data (phone, exact address/location) lives in *_private tables so that
-- public tables can be read by every signed-in user (and streamed through Realtime) without leaking contact details.

create table sectors (
  id          uuid primary key default gen_random_uuid(),
  code        text not null unique,               -- e.g. 'F-7'
  name        text not null,
  centre      geography(point, 4326) not null,
  created_at  timestamptz not null default now()
);
create index sectors_centre_gix on sectors using gist (centre);

create table profiles (
  id            uuid primary key references auth.users(id) on delete cascade,
  full_name     text not null default '',
  role          user_role not null default 'donor',
  verification  verification_status not null default 'pending',
  is_banned     boolean not null default false,
  sector_id     uuid references sectors(id),
  avatar_url    text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index profiles_role_idx on profiles (role, verification);

-- Private contact details: owner, admin and (after an accepted offer) the counterpart only. See 0004_rls.sql.
create table private_contacts (
  user_id         uuid primary key references profiles(id) on delete cascade,
  phone           text,
  address         text,
  exact_location  geography(point, 4326)
);

create table candidate_profiles (
  user_id     uuid primary key references profiles(id) on delete cascade,
  sector_id   uuid not null references sectors(id),
  bio         text not null default '',
  location    geography(point, 4326),             -- coarse (snapped) position, safe to show
  created_at  timestamptz not null default now()
);
create index candidate_profiles_sector_idx on candidate_profiles (sector_id);
create index candidate_profiles_loc_gix on candidate_profiles using gist (location);

create table provider_profiles (
  user_id           uuid primary key references profiles(id) on delete cascade,
  provider_type     provider_type not null,
  org_name          text not null,
  capacity_per_day  integer not null default 0 check (capacity_per_day >= 0),
  inventory_note    text not null default '',
  location          geography(point, 4326),
  created_at        timestamptz not null default now()
);
create index provider_profiles_loc_gix on provider_profiles using gist (location);

create table requests (
  id            uuid primary key default gen_random_uuid(),
  candidate_id  uuid not null references profiles(id),
  sector_id     uuid not null references sectors(id),
  type          request_type not null,
  title         text not null,
  quantity      integer not null check (quantity > 0),
  note          text not null default '',
  photo_path    text,
  urgency       urgency not null default 'normal',
  status        request_status not null default 'open',
  location      geography(point, 4326) not null,   -- coarse (snapped) position shown in the public feed
  expires_at    timestamptz not null default now() + interval '3 days',
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index requests_feed_idx on requests (status, sector_id, created_at desc);
create index requests_candidate_idx on requests (candidate_id);
create index requests_loc_gix on requests using gist (location);

create table request_private (
  request_id     uuid primary key references requests(id) on delete cascade,
  exact_location geography(point, 4326) not null,
  address_hint   text not null default ''
);

create table offers (
  id          uuid primary key default gen_random_uuid(),
  request_id  uuid not null references requests(id) on delete cascade,
  provider_id uuid not null references profiles(id),
  message     text not null default '',
  eta         timestamptz,
  listing_id  uuid,                                -- optional surplus listing this offer is fulfilled from
  status      offer_status not null default 'pending',
  created_at  timestamptz not null default now(),
  unique (request_id, provider_id)
);
create index offers_request_idx on offers (request_id);
create index offers_provider_idx on offers (provider_id);

create table surplus_listings (
  id              uuid primary key default gen_random_uuid(),
  provider_id     uuid not null references profiles(id),
  product_name    text not null,
  quantity        integer not null check (quantity > 0),
  unit            text not null default 'items',
  expires_at      timestamptz not null,
  photo_path      text,
  branch_address  text not null default '',
  location        geography(point, 4326),
  food_safe_confirmed boolean not null default false,
  is_active       boolean not null default true,
  created_at      timestamptz not null default now()
);
create index surplus_active_idx on surplus_listings (is_active, expires_at);
create index surplus_loc_gix on surplus_listings using gist (location);
alter table offers add constraint offers_listing_fk foreign key (listing_id) references surplus_listings(id) on delete set null;

create table delivery_events (
  id          uuid primary key default gen_random_uuid(),
  request_id  uuid not null references requests(id) on delete cascade,
  from_status request_status,
  to_status   request_status not null,
  actor_id    uuid references profiles(id),
  proof_path  text,
  note        text not null default '',
  created_at  timestamptz not null default now()
);
create index delivery_events_request_idx on delivery_events (request_id, created_at);

create table donation_offers (
  id           uuid primary key default gen_random_uuid(),
  donor_id     uuid not null references profiles(id),
  candidate_id uuid not null references profiles(id),
  sector_id    uuid not null references sectors(id),
  description  text not null,
  quantity     integer not null default 1 check (quantity > 0),
  mode         donation_mode not null default 'pickup',
  status       donation_status not null default 'pending',
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index donation_offers_candidate_idx on donation_offers (candidate_id, status);
create index donation_offers_donor_idx on donation_offers (donor_id);

create table notifications (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references profiles(id) on delete cascade,
  title      text not null,
  body       text not null default '',
  data       jsonb not null default '{}'::jsonb,
  read_at    timestamptz,
  created_at timestamptz not null default now()
);
create index notifications_user_idx on notifications (user_id, created_at desc);

create table device_tokens (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references profiles(id) on delete cascade,
  token      text not null unique,
  platform   text not null default 'android',
  created_at timestamptz not null default now()
);

create table reports (
  id          uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references profiles(id),
  target_type report_target not null,
  target_id   uuid not null,
  reason      text not null,
  status      report_status not null default 'open',
  created_at  timestamptz not null default now()
);
create index reports_status_idx on reports (status, created_at desc);

-- ======== supabase/migrations/0003_functions.sql ========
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

-- ======== supabase/migrations/0004_rls.sql ========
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

-- ======== supabase/migrations/0005_storage.sql ========
-- Waseelah 0005: private storage buckets. Object path convention: <user_id>/<uuid>.jpg
insert into storage.buckets (id, name, public) values
  ('request-photos', 'request-photos', false),
  ('listing-photos', 'listing-photos', false),
  ('proof-photos',   'proof-photos',   false)
on conflict (id) do nothing;

create policy "waseelah upload own folder" on storage.objects for insert to authenticated
  with check (bucket_id in ('request-photos', 'listing-photos', 'proof-photos') and (storage.foldername(name))[1] = auth.uid()::text);
create policy "waseelah read signed-in" on storage.objects for select to authenticated
  using (bucket_id in ('request-photos', 'listing-photos', 'proof-photos'));
create policy "waseelah delete own" on storage.objects for delete to authenticated
  using (bucket_id in ('request-photos', 'listing-photos', 'proof-photos') and (storage.foldername(name))[1] = auth.uid()::text);

-- ======== supabase/migrations/0006_views.sql ========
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

-- ======== supabase/migrations/0007_locations.sql ========
-- Waseelah 0007: candidates and providers set their position through functions that store the exact point privately
-- (private_contacts, visible only to the accepted counterpart) and publish only a coarse ~200 m point.
-- Direct writes to the public location columns are removed so a client can never publish a precise position.

create or replace function set_candidate_location(p_lat float8, p_lng float8, p_address text default '') returns void
language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); pt geography;
begin
  if uid is null or role_of(uid) <> 'candidate' then raise exception 'forbidden: only candidates set a candidate location' using errcode = '42501'; end if;
  if p_lat not between -90 and 90 or p_lng not between -180 and 180 then raise exception 'invalid_location: coordinates are out of range' using errcode = 'P0001'; end if;
  pt := st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography;
  update candidate_profiles set location = coarse_point(pt) where user_id = uid;
  insert into private_contacts (user_id, address, exact_location) values (uid, nullif(trim(p_address), ''), pt)
  on conflict (user_id) do update set address = coalesce(nullif(trim(p_address), ''), private_contacts.address), exact_location = pt;
end $$;

create or replace function set_provider_location(p_lat float8, p_lng float8, p_address text default '') returns void
language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); pt geography;
begin
  if uid is null or role_of(uid) not in ('organization', 'business') then raise exception 'forbidden: only providers set a branch location' using errcode = '42501'; end if;
  if p_lat not between -90 and 90 or p_lng not between -180 and 180 then raise exception 'invalid_location: coordinates are out of range' using errcode = 'P0001'; end if;
  pt := st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography;
  update provider_profiles set location = coarse_point(pt) where user_id = uid;
  insert into private_contacts (user_id, address, exact_location) values (uid, nullif(trim(p_address), ''), pt)
  on conflict (user_id) do update set address = coalesce(nullif(trim(p_address), ''), private_contacts.address), exact_location = pt;
end $$;

revoke update on candidate_profiles from authenticated;
grant  update (bio) on candidate_profiles to authenticated;
revoke update on provider_profiles from authenticated;
grant  update (org_name, capacity_per_day, inventory_note) on provider_profiles to authenticated;

-- ======== supabase/migrations/0008_offers_listings.sql ========
-- Waseelah 0008 (Phase 4): surplus listing RPC + offers view.

-- Providers publish surplus food at their saved branch spot (public point is already coarse).
create or replace function create_surplus_listing(
  p_product text, p_quantity int, p_unit text, p_expires_at timestamptz,
  p_photo_path text, p_branch_address text, p_food_safe boolean)
returns surplus_listings language plpgsql security definer set search_path = public, extensions as $$
declare uid uuid := auth.uid(); v_loc geography; l surplus_listings;
begin
  if uid is null or role_of(uid) not in ('organization', 'business') then raise exception 'forbidden: only providers publish surplus' using errcode = '42501'; end if;
  if not is_verified_user(uid) then raise exception 'not_verified' using errcode = '42501'; end if;
  if not coalesce(p_food_safe, false) then raise exception 'food_safety: please confirm the food is safe to eat' using errcode = 'P0001'; end if;
  if length(trim(coalesce(p_product, ''))) < 2 then raise exception 'invalid_listing: product name is too short' using errcode = 'P0001'; end if;
  if p_quantity is null or p_quantity < 1 or p_quantity > 10000 then raise exception 'invalid_listing: quantity must be between 1 and 10000' using errcode = 'P0001'; end if;
  if p_expires_at is null or p_expires_at <= now() or p_expires_at > now() + interval '7 days' then
    raise exception 'invalid_listing: expiry must be within the next 7 days' using errcode = 'P0001';
  end if;
  if (select count(*) from surplus_listings where provider_id = uid and created_at > now() - interval '24 hours') >= 20 then
    raise exception 'rate_limited: at most 20 listings per 24 hours' using errcode = 'P0001';
  end if;
  select location into v_loc from provider_profiles where user_id = uid;
  if v_loc is null then raise exception 'invalid_location: set your branch location first' using errcode = 'P0001'; end if;
  insert into surplus_listings (provider_id, product_name, quantity, unit, expires_at, photo_path, branch_address, location, food_safe_confirmed)
  values (uid, trim(p_product), p_quantity, coalesce(nullif(trim(p_unit), ''), 'items'), p_expires_at, p_photo_path, coalesce(trim(p_branch_address), ''), v_loc, true)
  returning * into l;
  return l;
end $$;

-- Providers see their offers with the request they belong to; candidates see offers on their own requests (RLS of offers applies).
create or replace view offers_view with (security_invoker = true) as
  select o.id, o.request_id, r.title as request_title, r.status as request_status, o.provider_id,
         pp.org_name, pp.provider_type, o.message, o.eta, o.listing_id, o.status, o.created_at
  from offers o join requests r on r.id = o.request_id join provider_profiles pp on pp.user_id = o.provider_id;
grant select on offers_view to authenticated;

-- ======== supabase/migrations/0009_phase5.sql ========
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

-- ======== supabase/seed.sql ========
-- Waseelah seed: all requested Islamabad sectors (approximate centres) + demo accounts for every role.
-- Demo password for every account: Demo@1234   (development only - delete these users before going to production)

-- ---------------------------------------------------------------- sectors
-- Centres are approximate: one latitude per sector letter, one longitude per sector number.
insert into sectors (code, name, centre)
select l.letter || '-' || n.num, 'Sector ' || l.letter || '-' || n.num,
       st_setsrid(st_makepoint(n.lon, l.lat), 4326)::geography
from (values ('F', 33.7260::float8), ('G', 33.7060), ('H', 33.6830), ('I', 33.6600)) as l(letter, lat)
join (values (5, 73.1000::float8), (6, 73.0800), (7, 73.0580), (8, 73.0400), (9, 73.0220), (10, 73.0050), (11, 72.9880)) as n(num, lon)
  on (l.letter in ('F', 'G') and n.num between 5 and 11) or (l.letter in ('H', 'I') and n.num between 8 and 11)
on conflict (code) do nothing;

-- ---------------------------------------------------------------- demo users
-- One single statement: no helper tables, so it also works where the SQL editor pools connections.
do $$
declare d record; v_id uuid; v_sector uuid;
begin
  for d in
    select * from jsonb_to_recordset('[
      {"email":"admin@waseelah.test",     "full_name":"Admin Aisha",           "role":"admin",        "sector":null,  "org_name":null,                  "provider_type":null,           "phone":"+92 300 0000001", "lat":null,    "lng":null},
      {"email":"donor@waseelah.test",     "full_name":"Donor Daniyal",         "role":"donor",        "sector":"F-7", "org_name":null,                  "provider_type":null,           "phone":"+92 300 0000002", "lat":null,    "lng":null},
      {"email":"candidate@waseelah.test", "full_name":"Candidate Bilal",       "role":"candidate",    "sector":"F-7", "org_name":null,                  "provider_type":null,           "phone":"+92 300 0000003", "lat":33.7215, "lng":73.0560},
      {"email":"candidate2@waseelah.test","full_name":"Candidate Sana",        "role":"candidate",    "sector":"G-9", "org_name":null,                  "provider_type":null,           "phone":"+92 300 0000004", "lat":33.6955, "lng":73.0230},
      {"email":"org@waseelah.test",       "full_name":"Saylani-style Kitchen", "role":"organization", "sector":"F-8", "org_name":"Rahmat Soup Kitchen",  "provider_type":"soup_kitchen", "phone":"+92 300 0000005", "lat":33.7140, "lng":73.0390},
      {"email":"business@waseelah.test",  "full_name":"Bakery Manager",        "role":"business",     "sector":"F-6", "org_name":"Golden Crust Bakery",  "provider_type":"bakery",       "phone":"+92 300 0000006", "lat":33.7290, "lng":73.0770}
    ]'::jsonb) as x(email text, full_name text, role text, sector text, org_name text, provider_type text, phone text, lat float8, lng float8)
  loop
    select id into v_id from auth.users where email = d.email;
    if v_id is null then
      v_id := gen_random_uuid();
      select id into v_sector from sectors where code = d.sector;
      insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data,
                              created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change)
      values ('00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated', d.email,
              crypt('Demo@1234', gen_salt('bf')), now(), '{"provider":"email","providers":["email"]}'::jsonb,
              jsonb_strip_nulls(jsonb_build_object('full_name', d.full_name, 'role', d.role, 'phone', d.phone, 'sector_id', v_sector,
                                                   'org_name', d.org_name, 'provider_type', d.provider_type)),
              now(), now(), '', '', '', '');
      insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
      values (gen_random_uuid(), v_id, v_id::text, jsonb_build_object('sub', v_id::text, 'email', d.email), 'email', now(), now(), now());
    end if;

    -- the signup trigger created the profile; approve the demo account (admin is promoted explicitly)
    update profiles set verification = 'approved', role = case when d.role = 'admin' then 'admin'::user_role else role end where id = v_id;

    if d.role = 'candidate' then
      update candidate_profiles set location = coarse_point(st_setsrid(st_makepoint(d.lng, d.lat), 4326)::geography),
             bio = 'Volunteer for ' || d.sector || ' - hospital front and market area.' where user_id = v_id;
    elsif d.role in ('organization', 'business') then
      update provider_profiles set location = coarse_point(st_setsrid(st_makepoint(d.lng, d.lat), 4326)::geography),
             capacity_per_day = case when d.provider_type = 'soup_kitchen' then 150 else 40 end,
             inventory_note = case when d.provider_type = 'soup_kitchen' then 'Cooked meals, daily.' else 'Bread, buns and pastries close to expiry.' end
       where user_id = v_id;
    end if;

    update private_contacts set phone = d.phone,
           address = case when d.role = 'candidate' then 'House 12, Street 4, ' || d.sector when d.org_name is not null then d.org_name || ', ' || d.sector else null end,
           exact_location = case when d.lat is not null then st_setsrid(st_makepoint(d.lng, d.lat), 4326)::geography end
     where user_id = v_id;
  end loop;
end $$;

-- ---------------------------------------------------------------- demo requests in different lifecycle stages
do $$
declare
  c1 uuid; c2 uuid; org uuid; biz uuid; s7 uuid; s9 uuid; r uuid;
begin
  select id into c1 from auth.users where email = 'candidate@waseelah.test';
  select id into c2 from auth.users where email = 'candidate2@waseelah.test';
  select id into org from auth.users where email = 'org@waseelah.test';
  select id into biz from auth.users where email = 'business@waseelah.test';
  select id into s7 from sectors where code = 'F-7';
  select id into s9 from sectors where code = 'G-9';
  if exists (select 1 from requests) then return; end if;

  -- open
  insert into requests (candidate_id, sector_id, type, title, quantity, note, urgency, location)
  values (c1, s7, 'food', 'Meals for 6 people outside the hospital', 6, 'Family waiting outside the emergency ward.', 'high', coarse_point(st_setsrid(st_makepoint(73.0562, 33.7218), 4326)::geography)) returning id into r;
  insert into request_private values (r, st_setsrid(st_makepoint(73.0562, 33.7218), 4326)::geography, 'Gate 2, near the bus stop');
  insert into delivery_events (request_id, to_status, actor_id) values (r, 'open', c1);

  -- offered
  insert into requests (candidate_id, sector_id, type, title, quantity, note, urgency, status, location)
  values (c1, s7, 'clothes', 'Winter clothes for 4 children', 4, 'Sizes 6-10 years.', 'critical', 'offered', coarse_point(st_setsrid(st_makepoint(73.0540, 33.7200), 4326)::geography)) returning id into r;
  insert into request_private values (r, st_setsrid(st_makepoint(73.0540, 33.7200), 4326)::geography, 'Under the F-7 markaz flyover');
  insert into delivery_events (request_id, from_status, to_status, actor_id) values (r, null, 'open', c1), (r, 'open', 'offered', org);
  insert into offers (request_id, provider_id, message, status) values (r, org, 'We can send jackets tomorrow morning.', 'pending');

  -- out for delivery (accepted offer from the bakery's listing)
  insert into requests (candidate_id, sector_id, type, title, quantity, note, urgency, status, location)
  values (c2, s9, 'food', 'Bread and buns for 10 people', 10, 'Dhaba workers and families.', 'normal', 'out_for_delivery', coarse_point(st_setsrid(st_makepoint(73.0230, 33.6955), 4326)::geography)) returning id into r;
  insert into request_private values (r, st_setsrid(st_makepoint(73.0230, 33.6955), 4326)::geography, 'Behind G-9 markaz');
  insert into delivery_events (request_id, from_status, to_status, actor_id) values
    (r, null, 'open', c2), (r, 'open', 'offered', biz), (r, 'offered', 'accepted', c2), (r, 'accepted', 'out_for_delivery', biz);
  insert into offers (request_id, provider_id, message, status) values (r, biz, 'Fresh bread, collected before closing.', 'accepted');

  -- closed
  insert into requests (candidate_id, sector_id, type, title, quantity, note, urgency, status, location)
  values (c1, s7, 'ration', 'Monthly ration for one widow''s family', 1, '', 'normal', 'closed', coarse_point(st_setsrid(st_makepoint(73.0580, 33.7230), 4326)::geography)) returning id into r;
  insert into request_private values (r, st_setsrid(st_makepoint(73.0580, 33.7230), 4326)::geography, 'Katchi abadi, lane 3');
  insert into delivery_events (request_id, from_status, to_status, actor_id, proof_path) values
    (r, null, 'open', c1, null), (r, 'open', 'offered', org, null), (r, 'offered', 'accepted', c1, null), (r, 'accepted', 'out_for_delivery', org, null),
    (r, 'out_for_delivery', 'received', c1, null), (r, 'received', 'distributed', c1, 'demo/proof.jpg'), (r, 'distributed', 'closed', c1, null);
  insert into offers (request_id, provider_id, message, status) values (r, org, 'Ration pack from our store.', 'accepted');

  -- surplus listing from the bakery (expires in 6 hours) + a donor offer
  insert into surplus_listings (provider_id, product_name, quantity, unit, expires_at, branch_address, location, food_safe_confirmed)
  values (biz, 'Dinner rolls', 24, 'pieces', now() + interval '6 hours', 'Golden Crust, F-6 Super Market', coarse_point(st_setsrid(st_makepoint(73.0770, 33.7290), 4326)::geography), true);
  insert into donation_offers (donor_id, candidate_id, sector_id, description, quantity, mode)
  select d.id, c1, s7, 'Cooked biryani, enough for 3 people', 3, 'pickup' from auth.users d where d.email = 'donor@waseelah.test';
end $$;

