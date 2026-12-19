-- Grant the minimum table privileges needed by the signed-in ATLAS client.
-- RLS policies remain the row-level authorization boundary.
grant usage on schema public to authenticated;

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.posts to authenticated;
grant select, insert, update, delete on public.follows to authenticated;
grant select, insert, delete on public.post_likes to authenticated;
grant select, insert, delete on public.saved_posts to authenticated;
grant select, insert, update, delete on public.comments to authenticated;
grant select, insert, update on public.conversations to authenticated;
grant select, insert, delete on public.conversation_members to authenticated;
grant select, insert on public.messages to authenticated;
grant select, update on public.notifications to authenticated;
grant select, insert, delete on public.user_blocks to authenticated;
grant select, insert, update on public.reports to authenticated;
grant select on public.atlas_admins to authenticated;
grant select, insert on public.stories to authenticated;
grant select, insert, update on public.business_listings to authenticated;
