create table if not exists public.listings (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  category text not null check (category in ('property', 'car')),
  title text not null check (char_length(title) between 3 and 140),
  description text not null default '' check (char_length(description) <= 5000),
  city text not null check (char_length(city) between 1 and 100),
  price numeric(14, 2) check (price is null or price >= 0),
  price_display text not null default '',
  contact_phone text check (contact_phone is null or contact_phone ~ '^[+0-9() -]{7,25}$'),
  image_urls text[] not null default '{}',
  currency text not null default 'EGP' check (currency ~ '^[A-Z]{3}$'),
  status text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists listings_public_category_city_idx
  on public.listings (category, city, created_at desc)
  where status = 'published';
create index if not exists listings_owner_created_idx
  on public.listings (owner_id, created_at desc);

alter table public.listings enable row level security;

create policy "Anyone can read published listings"
  on public.listings for select
  using (status = 'published');

create policy "Owners can read their own listings"
  on public.listings for select to authenticated
  using (auth.uid() = owner_id);

create policy "Owners can create their own listings"
  on public.listings for insert to authenticated
  with check (auth.uid() = owner_id);

create policy "Owners can update their own listings"
  on public.listings for update to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

create policy "Owners can delete their own listings"
  on public.listings for delete to authenticated
  using (auth.uid() = owner_id);

-- SQL grants allow the roles to call the table; RLS policies above still
-- decide which rows each role can read or change.
grant select on table public.listings to anon, authenticated;
grant insert, update, delete on table public.listings to authenticated;

-- Backward-compatible columns for an existing table.
alter table public.listings alter column price drop not null;
alter table public.listings add column if not exists price_display text not null default '';
alter table public.listings add column if not exists contact_phone text;
alter table public.listings add column if not exists image_urls text[] not null default '{}';

-- Public listing photos; uploads stay inside a user-specific folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('listing-images', 'listing-images', true, 5242880, array['image/jpeg','image/png','image/webp','image/avif'])
on conflict (id) do update set public = true, file_size_limit = 5242880, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can view listing images" on storage.objects;
drop policy if exists "Users upload own listing images" on storage.objects;
drop policy if exists "Users update own listing images" on storage.objects;
drop policy if exists "Users delete own listing images" on storage.objects;
create policy "Public can view listing images" on storage.objects for select
  using (bucket_id = 'listing-images');
create policy "Users upload own listing images" on storage.objects for insert to authenticated
  with check (bucket_id = 'listing-images' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users update own listing images" on storage.objects for update to authenticated
  using (bucket_id = 'listing-images' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'listing-images' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "Users delete own listing images" on storage.objects for delete to authenticated
  using (bucket_id = 'listing-images' and (storage.foldername(name))[1] = auth.uid()::text);
