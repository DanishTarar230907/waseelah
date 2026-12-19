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

