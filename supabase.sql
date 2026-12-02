-- Supabase Dashboard → SQL Editor → New query → paste → Run

create table if not exists public.site_images (
  id uuid primary key default gen_random_uuid(),
  category text not null check (category in ('service','fleet','gallery')),
  title text,
  url text not null,
  path text not null,
  sort int default 0,
  created_at timestamptz default now()
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz default now(),
  service text check (char_length(service) < 50),
  mode text check (char_length(mode) < 50),
  from_loc text check (char_length(from_loc) < 200),
  to_loc text check (char_length(to_loc) < 200),
  travel_at text check (char_length(travel_at) < 50),
  vehicle text check (char_length(vehicle) < 60),
  source text check (char_length(source) < 20),
  status text default 'new'
);

alter table public.site_images enable row level security;
alter table public.bookings enable row level security;

create policy "images public read" on public.site_images for select using (true);
create policy "images admin write" on public.site_images for all to authenticated using (true) with check (true);

create policy "bookings public insert" on public.bookings for insert to anon, authenticated with check (true);
create policy "bookings admin read" on public.bookings for select to authenticated using (true);
create policy "bookings admin update" on public.bookings for update to authenticated using (true) with check (true);

insert into storage.buckets (id, name, public) values ('site-images', 'site-images', true)
on conflict (id) do nothing;

create policy "site-images public read" on storage.objects for select using (bucket_id = 'site-images');
create policy "site-images admin insert" on storage.objects for insert to authenticated with check (bucket_id = 'site-images');
create policy "site-images admin delete" on storage.objects for delete to authenticated using (bucket_id = 'site-images');
