-- ATLAS: indexes for foreign-key columns identified by the Supabase performance advisor.
-- Safe to apply more than once.
create index if not exists comments_author_id_idx on public.comments (author_id);
create index if not exists conversation_members_user_id_idx on public.conversation_members (user_id);
create index if not exists conversations_created_by_idx on public.conversations (created_by);
create index if not exists messages_sender_id_idx on public.messages (sender_id);
create index if not exists notifications_actor_id_idx on public.notifications (actor_id);
create index if not exists notifications_post_id_idx on public.notifications (post_id);
create index if not exists post_likes_post_id_idx on public.post_likes (post_id);
create index if not exists reports_reported_user_id_idx on public.reports (reported_user_id);
create index if not exists reports_reported_post_id_idx on public.reports (reported_post_id);
create index if not exists saved_posts_post_id_idx on public.saved_posts (post_id);
