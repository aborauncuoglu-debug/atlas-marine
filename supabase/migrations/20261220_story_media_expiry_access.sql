-- Keep private story media access aligned with the stories table policy.
-- Signed URLs are issued by the client only until the story's remaining lifetime.
drop policy if exists "ATLAS story media readable by story viewers" on storage.objects;
create policy "ATLAS story media readable by story viewers"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'story-media'
  and exists (
    select 1
    from public.stories s
    where s.media_path = objects.name
      and s.expires_at > now()
      and not private.atlas_users_blocked((select auth.uid()), s.user_id)
      and (
        s.user_id = (select auth.uid())
        or exists (
          select 1 from public.profiles p
          where p.id = s.user_id and p.is_private = false
        )
        or exists (
          select 1 from public.follows f
          where f.follower_id = (select auth.uid())
            and f.following_id = s.user_id
            and f.status = 'accepted'
        )
      )
  )
);
