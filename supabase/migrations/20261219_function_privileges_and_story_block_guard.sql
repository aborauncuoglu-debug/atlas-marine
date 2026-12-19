-- ATLAS: restrict helper function execution and ensure block checks are scoped.
create or replace function public.atlas_users_blocked(user_a uuid, user_b uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as 'select auth.uid() in (user_a, user_b) and exists (
  select 1 from public.user_blocks
  where (blocker_id = user_a and blocked_id = user_b)
     or (blocker_id = user_b and blocked_id = user_a)
)';
revoke all on function public.atlas_users_blocked(uuid, uuid) from public, anon;
grant execute on function public.atlas_users_blocked(uuid, uuid) to authenticated;

revoke all on function public.is_atlas_conversation_member(uuid) from public, anon;
grant execute on function public.is_atlas_conversation_member(uuid) to authenticated;
revoke all on function public.is_atlas_conversation_creator(uuid) from public, anon;
grant execute on function public.is_atlas_conversation_creator(uuid) to authenticated;

revoke all on function public.create_profile_for_new_user() from public, anon, authenticated;
revoke all on function public.add_atlas_conversation_creator() from public, anon, authenticated;
revoke all on function public.atlas_notify_follow_event() from public, anon, authenticated;
revoke all on function public.atlas_notify_post_activity() from public, anon, authenticated;
revoke all on function public.atlas_notify_comment_activity() from public, anon, authenticated;
revoke all on function public.atlas_notify_message_activity() from public, anon, authenticated;

drop policy if exists "ATLAS stories visible to allowed viewers" on public.stories;
create policy "ATLAS stories visible to allowed viewers" on public.stories
for select to authenticated
using (
  expires_at > now()
  and not public.atlas_users_blocked(auth.uid(), user_id)
  and (
    user_id = auth.uid()
    or exists (
      select 1 from public.profiles p
      where p.id = stories.user_id and p.is_private = false
    )
    or exists (
      select 1 from public.follows f
      where f.follower_id = auth.uid()
        and f.following_id = stories.user_id
        and f.status = 'accepted'
    )
  )
);
