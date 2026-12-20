-- ATLAS story likes: persistent likes with owner notifications.
create table if not exists public.story_likes (
  story_id uuid not null references public.stories(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (story_id, user_id)
);
create index if not exists story_likes_user_created_idx on public.story_likes(user_id, created_at desc);
alter table public.story_likes enable row level security;
drop policy if exists "ATLAS story likes readable by story viewers" on public.story_likes;
create policy "ATLAS story likes readable by story viewers" on public.story_likes
for select to authenticated using (
  exists (
    select 1 from public.stories s
    where s.id = story_likes.story_id and s.expires_at > now()
      and not private.atlas_users_blocked((select auth.uid()), s.user_id)
      and (
        s.user_id = (select auth.uid())
        or exists (select 1 from public.profiles p where p.id=s.user_id and p.is_private=false)
        or exists (select 1 from public.follows f where f.follower_id=(select auth.uid()) and f.following_id=s.user_id and f.status='accepted')
      )
  )
);
drop policy if exists "ATLAS users like visible stories" on public.story_likes;
create policy "ATLAS users like visible stories" on public.story_likes
for insert to authenticated with check (
  user_id = (select auth.uid())
  and exists (
    select 1 from public.stories s
    where s.id = story_likes.story_id and s.user_id <> (select auth.uid()) and s.expires_at > now()
      and not private.atlas_users_blocked((select auth.uid()), s.user_id)
      and (
        exists (select 1 from public.profiles p where p.id=s.user_id and p.is_private=false)
        or exists (select 1 from public.follows f where f.follower_id=(select auth.uid()) and f.following_id=s.user_id and f.status='accepted')
      )
  )
);
drop policy if exists "ATLAS users remove own story likes" on public.story_likes;
create policy "ATLAS users remove own story likes" on public.story_likes
for delete to authenticated using (user_id = (select auth.uid()));
grant select, insert, delete on public.story_likes to authenticated;

alter table public.notifications add column if not exists story_id uuid references public.stories(id) on delete cascade;
alter table public.notifications drop constraint if exists notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check
check (kind = any (array['follow','follow_request','like','comment','message','tag','story_like']::text[]));

create or replace function public.atlas_notify_story_like()
returns trigger language plpgsql security definer set search_path = public
as $$
declare story_author uuid;
begin
  select user_id into story_author from public.stories where id = new.story_id;
  if story_author is null or story_author = new.user_id then return new; end if;
  if private.atlas_users_blocked(new.user_id, story_author) then return new; end if;
  insert into public.notifications(recipient_id, actor_id, kind, story_id)
  values (story_author, new.user_id, 'story_like', new.story_id);
  return new;
end;
$$;
drop trigger if exists atlas_story_like_notification on public.story_likes;
create trigger atlas_story_like_notification after insert on public.story_likes
for each row execute function public.atlas_notify_story_like();
