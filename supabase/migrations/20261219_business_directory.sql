-- ATLAS maritime and local business directory
-- Run after 20261219_admin_privacy_controls.sql.
create table if not exists public.business_listings (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 2 and 100),
  category text not null check (category in ('marina','service','fuel','chandlery','food','tourism')),
  area text not null check (char_length(trim(area)) between 2 and 100),
  address text,
  description text,
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists business_listings_approved_area_idx
  on public.business_listings(category, area, name) where status = 'approved';
create index if not exists business_listings_owner_created_idx
  on public.business_listings(owner_id, created_at desc);
alter table public.business_listings enable row level security;
drop policy if exists "Approved listings and own submissions are visible" on public.business_listings;
create policy "Approved listings and own submissions are visible"
  on public.business_listings for select to authenticated
  using (
    status = 'approved'
    or owner_id = auth.uid()
    or exists (select 1 from public.atlas_admins a where a.user_id = auth.uid())
  );
drop policy if exists "Members submit pending business listings" on public.business_listings;
create policy "Members submit pending business listings"
  on public.business_listings for insert to authenticated
  with check (owner_id = auth.uid() and status = 'pending');
drop policy if exists "Owners edit pending business listings" on public.business_listings;
create policy "Owners edit pending business listings"
  on public.business_listings for update to authenticated
  using (owner_id = auth.uid() and status = 'pending')
  with check (owner_id = auth.uid() and status = 'pending');
drop policy if exists "Admins moderate business listings" on public.business_listings;
create policy "Admins moderate business listings"
  on public.business_listings for update to authenticated
  using (exists (select 1 from public.atlas_admins a where a.user_id = auth.uid()))
  with check (exists (select 1 from public.atlas_admins a where a.user_id = auth.uid()));
