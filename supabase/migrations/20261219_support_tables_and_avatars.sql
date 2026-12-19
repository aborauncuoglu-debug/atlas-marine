-- ATLAS missing support tables and avatar storage
-- Date: 2026-12-19
-- Safe to run repeatedly. Apply after the initial schema.sql.

create table if not exists public.user_blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  constraint user_blocks_no_self_block check (blocker_id <> blocked_id)
);

create index if not exists user_blocks_blocked_idx
  on public.user_blocks(blocked_id, blocker_id);

alter table public.user_blocks enable row level security;

drop policy if exists "Users read own blocks" on public.user_blocks;
create policy "Users read own blocks"
  on public.user_blocks for select to authenticated
  using (auth.uid() = blocker_id);

drop policy if exists "Users create own blocks" on public.user_blocks;
create policy "Users create own blocks"
  on public.user_blocks for insert to authenticated
  with check (auth.uid() = blocker_id and blocker_id <> blocked_id);

drop policy if exists "Users remove own blocks" on public.user_blocks;
create policy "Users remove own blocks"
  on public.user_blocks for delete to authenticated
  using (auth.uid() = blocker_id);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reported_post_id uuid not null references public.posts(id) on delete cascade,
  reason text not null check (char_length(reason) between 2 and 80),
  details text not null default '' check (char_length(details) <= 2000),
  status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')),
  created_at timestamptz not null default now(),
  constraint reports_one_per_user_post unique (reporter_id, reported_post_id)
);

create index if not exists reports_status_created_idx
  on public.reports(status, created_at desc);

alter table public.reports enable row level security;

drop policy if exists "Users submit reports about posts" on public.reports;
create policy "Users submit reports about posts"
  on public.reports for insert to authenticated
  with check (auth.uid() = reporter_id);

drop policy if exists "Users read own reports" on public.reports;
create policy "Users read own reports"
  on public.reports for select to authenticated
  using (auth.uid() = reporter_id);

-- The client profile editor uploads to the avatars bucket and uses public URLs.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'avatars',
  'avatars',
  true,
  5242880,
  array['image/jpeg','image/png','image/webp']
)
on conflict (id) do update
set public = true,
    file_size_limit = 5242880,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "ATLAS avatars are publicly readable" on storage.objects;
create policy "ATLAS avatars are publicly readable"
  on storage.objects for select
  using (bucket_id = 'avatars');

drop policy if exists "ATLAS users upload own avatar" on storage.objects;
create policy "ATLAS users upload own avatar"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "ATLAS users update own avatar" on storage.objects;
create policy "ATLAS users update own avatar"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists "ATLAS users delete own avatar" on storage.objects;
create policy "ATLAS users delete own avatar"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- Notes:
-- 1. Avatars are currently public, matching getPublicUrl() in index.html.
--    Private-profile media requires a later signed-URL redesign.
-- 2. Reports are user-submittable but are not visible to moderators yet.
--    A trusted moderation role / dashboard must be implemented before public launch.
-- 3. The unique report constraint avoids repeated reports by one account
--    for the same post. The UI should display a friendly duplicate-report message.
