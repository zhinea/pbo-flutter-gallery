create table if not exists public.photos (
  id          bigint generated always as identity primary key,
  title       text not null check (length(trim(title)) > 0),
  description text,
  image_url   text not null,
  image_path  text not null,
  created_at  timestamptz not null default now()
);

grant select, insert, update, delete on public.photos to anon, authenticated;

alter table public.photos enable row level security;
drop policy if exists "photos_all" on public.photos;
create policy "photos_all" on public.photos
  for all to anon, authenticated
  using (true) with check (true);

-- Realtime
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public' and tablename = 'photos'
  ) then
    alter publication supabase_realtime add table public.photos;
  end if;
end $$;

-- Bucket publik untuk file gambar
insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict (id) do nothing;

drop policy if exists "photos_files_all" on storage.objects;
create policy "photos_files_all" on storage.objects
  for all to anon, authenticated
  using (bucket_id = 'photos') with check (bucket_id = 'photos');