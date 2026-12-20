-- ATLAS community reviews for approved maritime businesses
create table if not exists public.business_reviews (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references public.business_listings(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  comment text not null default '' check (char_length(comment) <= 1000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint business_reviews_one_per_member unique (listing_id, author_id)
);
create index if not exists business_reviews_listing_created_idx
  on public.business_reviews (listing_id, created_at desc);
alter table public.business_reviews enable row level security;
drop policy if exists "Members read reviews for approved listings" on public.business_reviews;
create policy "Members read reviews for approved listings"
  on public.business_reviews for select to authenticated
  using (exists (select 1 from public.business_listings b where b.id = listing_id and b.status = 'approved'));
drop policy if exists "Members review approved listings" on public.business_reviews;
create policy "Members review approved listings"
  on public.business_reviews for insert to authenticated
  with check (author_id = (select auth.uid()) and exists (select 1 from public.business_listings b where b.id = listing_id and b.status = 'approved'));
drop policy if exists "Members edit own reviews" on public.business_reviews;
create policy "Members edit own reviews"
  on public.business_reviews for update to authenticated
  using (author_id = (select auth.uid()) and exists (select 1 from public.business_listings b where b.id = listing_id and b.status = 'approved'))
  with check (author_id = (select auth.uid()) and exists (select 1 from public.business_listings b where b.id = listing_id and b.status = 'approved'));
drop policy if exists "Members delete own reviews" on public.business_reviews;
create policy "Members delete own reviews"
  on public.business_reviews for delete to authenticated
  using (author_id = (select auth.uid()));
grant select, insert, update, delete on public.business_reviews to authenticated;
