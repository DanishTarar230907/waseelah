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
