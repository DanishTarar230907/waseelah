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
