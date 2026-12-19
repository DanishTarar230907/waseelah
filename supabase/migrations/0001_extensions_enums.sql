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
