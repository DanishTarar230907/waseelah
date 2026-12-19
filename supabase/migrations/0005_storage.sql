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
