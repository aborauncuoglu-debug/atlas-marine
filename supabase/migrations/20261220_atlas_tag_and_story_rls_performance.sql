create index if not exists post_tags_created_by_idx on public.post_tags (created_by);
create index if not exists post_tags_tagged_user_id_idx on public.post_tags (tagged_user_id);

drop policy if exists "Authors manage tags on own posts" on public.post_tags;
create policy "Authors manage tags on own posts"
on public.post_tags for insert to authenticated
with check (
  created_by = (select auth.uid())
  and exists (
    select 1 from public.posts p
    where p.id = post_tags.post_id
      and p.author_id = (select auth.uid())
  )
);

drop policy if exists "Authors remove tags on own posts" on public.post_tags;
create policy "Authors remove tags on own posts"
on public.post_tags for delete to authenticated
using (
  created_by = (select auth.uid())
  and exists (
    select 1 from public.posts p
    where p.id = post_tags.post_id
      and p.author_id = (select auth.uid())
  )
);

drop policy if exists "Users create tag notifications" on public.notifications;
create policy "Users create tag notifications"
on public.notifications for insert to authenticated
with check (
  actor_id = (select auth.uid())
  and kind = 'tag'
  and recipient_id <> (select auth.uid())
  and exists (
    select 1 from public.posts p
    where p.id = notifications.post_id
      and p.author_id = (select auth.uid())
  )
);

drop policy if exists "ATLAS stories visible to allowed viewers" on public.stories;
drop policy if exists "ATLAS users can view their complete story archive" on public.stories;
create policy "ATLAS stories visible to allowed viewers"
on public.stories for select to authenticated
using (
  user_id = (select auth.uid())
  or (
    expires_at > now()
    and not private.atlas_users_blocked((select auth.uid()), user_id)
    and (
      exists (
        select 1 from public.profiles p
        where p.id = stories.user_id and p.is_private = false
      )
      or exists (
        select 1 from public.follows f
        where f.follower_id = (select auth.uid())
          and f.following_id = stories.user_id
          and f.status = 'accepted'
      )
    )
  )
);