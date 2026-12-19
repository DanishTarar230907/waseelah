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
