create table if not exists public.post_tags (
 id uuid primary key default gen_random_uuid(),
 post_id uuid not null references public.posts(id) on delete cascade,
 tagged_user_id uuid not null references public.profiles(id) on delete cascade,
 created_by uuid not null references public.profiles(id) on delete cascade,
 x numeric not null default 0.5 check (x >= 0 and x <= 1),
 y numeric not null default 0.5 check (y >= 0 and y <= 1),
 created_at timestamptz not null default now(),
 unique(post_id, tagged_user_id)
);
alter table public.post_tags enable row level security;
create policy "Post viewers can read people tags" on public.post_tags for select to authenticated using (exists (select 1 from public.posts p where p.id=post_id));
create policy "Authors manage tags on own posts" on public.post_tags for insert to authenticated with check (created_by=auth.uid() and exists (select 1 from public.posts p where p.id=post_id and p.author_id=auth.uid()));
create policy "Authors remove tags on own posts" on public.post_tags for delete to authenticated using (created_by=auth.uid() and exists (select 1 from public.posts p where p.id=post_id and p.author_id=auth.uid()));
alter table public.notifications drop constraint if exists notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check check (kind = any (array['follow','follow_request','like','comment','message','tag']));
create policy "Users create tag notifications" on public.notifications for insert to authenticated with check (actor_id=auth.uid() and kind='tag' and recipient_id<>auth.uid() and exists (select 1 from public.posts p where p.id=post_id and p.author_id=auth.uid()));
