-- ATLAS moderation foundation
-- Run after supabase/schema.sql in the Supabase SQL Editor.
-- This migration adds user blocking and user-submitted reports.
-- Admin review workflows and cross-table visibility filtering are separate follow-up work.

create table if not exists public.user_blocks (
  blocker_id uuid not null references public.profiles(id) on delete cascade,
  blocked_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  constraint user_blocks_no_self check (blocker_id <> blocked_id)
);

create index if not exists user_blocks_blocked_idx
  on public.user_blocks(blocked_id, blocker_id);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles(id) on delete cascade,
  reported_user_id uuid references public.profiles(id) on delete cascade,
  reported_post_id uuid references public.posts(id) on delete cascade,
  reason text not null check (reason in (
    'spam', 'harassment', 'inappropriate', 'fraud', 'impersonation', 'other'
  )),
  details text not null default '' check (char_length(details) <= 2000),
  status text not null default 'pending' check (status in ('pending', 'reviewing', 'resolved', 'dismissed')),
  created_at timestamptz not null default now(),
  constraint reports_exactly_one_target check (
    (reported_user_id is not null)::integer +
    (reported_post_id is not null)::integer = 1
  ),
  constraint reports_no_self check (
    reported_user_id is null or reporter_id <> reported_user_id
  )
);

create index if not exists reports_status_created_idx
  on public.reports(status, created_at desc);
create index if not exists reports_reporter_created_idx
  on public.reports(reporter_id, created_at desc);

alter table public.user_blocks enable row level security;
alter table public.reports enable row level security;

drop policy if exists "Users read their own blocks" on public.user_blocks;
create policy "Users read their own blocks"
  on public.user_blocks for select to authenticated
  using (auth.uid() = blocker_id);

drop policy if exists "Users block as themselves" on public.user_blocks;
create policy "Users block as themselves"
  on public.user_blocks for insert to authenticated
  with check (auth.uid() = blocker_id);

drop policy if exists "Users remove their own blocks" on public.user_blocks;
create policy "Users remove their own blocks"
  on public.user_blocks for delete to authenticated
  using (auth.uid() = blocker_id);

drop policy if exists "Users read their own reports" on public.reports;
create policy "Users read their own reports"
  on public.reports for select to authenticated
  using (auth.uid() = reporter_id);

drop policy if exists "Users submit reports as themselves" on public.reports;
create policy "Users submit reports as themselves"
  on public.reports for insert to authenticated
  with check (auth.uid() = reporter_id);

-- Deliberately no client UPDATE/DELETE policy for reports.
-- Moderation status changes must be performed by a trusted server/admin workflow.
-- This migration does not yet filter feeds or messages based on blocks.


-- Enforce blocks at the database layer, not only in the browser feed.
drop policy if exists "Authenticated users read posts" on public.posts;
create policy "Authenticated users read posts"
  on public.posts for select to authenticated
  using (
    not exists (
      select 1 from public.user_blocks b
      where (b.blocker_id = auth.uid() and b.blocked_id = posts.author_id)
         or (b.blocker_id = posts.author_id and b.blocked_id = auth.uid())
    )
  );

drop policy if exists "Members read messages" on public.messages;
create policy "Members read messages" on public.messages for select to authenticated
  using (
    public.is_atlas_conversation_member(conversation_id)
    and not exists (
      select 1
      from public.user_blocks b
      join public.conversation_members cm
        on cm.conversation_id = messages.conversation_id
       and cm.user_id = b.blocked_id
      where b.blocker_id = auth.uid()
    )
    and not exists (
      select 1
      from public.user_blocks b
      join public.conversation_members cm
        on cm.conversation_id = messages.conversation_id
       and cm.user_id = b.blocker_id
      where b.blocked_id = auth.uid()
    )
  );

drop policy if exists "Members send messages as themselves" on public.messages;
create policy "Members send messages as themselves" on public.messages for insert to authenticated
  with check (
    auth.uid() = sender_id
    and public.is_atlas_conversation_member(conversation_id)
    and not exists (
      select 1
      from public.user_blocks b
      join public.conversation_members cm
        on cm.conversation_id = messages.conversation_id
       and cm.user_id = b.blocked_id
      where b.blocker_id = auth.uid()
    )
    and not exists (
      select 1
      from public.user_blocks b
      join public.conversation_members cm
        on cm.conversation_id = messages.conversation_id
       and cm.user_id = b.blocker_id
      where b.blocked_id = auth.uid()
    )
  );
