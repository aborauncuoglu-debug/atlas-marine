-- ATLAS trusted notification generation
-- Run after schema.sql and moderation.sql.
-- Clients can read/update their own notifications but cannot forge notifications for others.

drop policy if exists "Users create notifications as actors" on public.notifications;

create or replace function public.atlas_notify_follow_event()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  notification_kind text;
begin
  if tg_op = 'INSERT' then
    notification_kind := case when new.status = 'pending' then 'follow_request' else 'follow' end;
  elsif tg_op = 'UPDATE' and old.status = 'pending' and new.status = 'accepted' then
    notification_kind := 'follow';
  else
    return new;
  end if;

  if new.follower_id <> new.following_id
     and not public.atlas_users_blocked(new.follower_id, new.following_id) then
    insert into public.notifications(recipient_id, actor_id, kind)
    values (new.following_id, new.follower_id, notification_kind);
  end if;
  return new;
end;
$$;

drop trigger if exists atlas_follow_notification on public.follows;
create trigger atlas_follow_notification
after insert or update of status on public.follows
for each row execute function public.atlas_notify_follow_event();

create or replace function public.atlas_notify_post_activity()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  post_author uuid;
  event_kind text;
begin
  select author_id into post_author from public.posts where id = new.post_id;
  if post_author is null or post_author = new.user_id then
    return new;
  end if;
  if public.atlas_users_blocked(new.user_id, post_author) then
    return new;
  end if;
  insert into public.notifications(recipient_id, actor_id, kind, post_id)
  values (post_author, new.user_id, 'like', new.post_id);
  return new;
end;
$$;

drop trigger if exists atlas_like_notification on public.post_likes;
create trigger atlas_like_notification
after insert on public.post_likes
for each row execute function public.atlas_notify_post_activity();

create or replace function public.atlas_notify_comment_activity()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  post_author uuid;
begin
  select author_id into post_author from public.posts where id = new.post_id;
  if post_author is null or post_author = new.author_id then
    return new;
  end if;
  if public.atlas_users_blocked(new.author_id, post_author) then
    return new;
  end if;
  insert into public.notifications(recipient_id, actor_id, kind, post_id)
  values (post_author, new.author_id, 'comment', new.post_id);
  return new;
end;
$$;

drop trigger if exists atlas_comment_notification on public.comments;
create trigger atlas_comment_notification
after insert on public.comments
for each row execute function public.atlas_notify_comment_activity();

create or replace function public.atlas_notify_message_activity()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.notifications(recipient_id, actor_id, kind)
  select cm.user_id, new.sender_id, 'message'
  from public.conversation_members cm
  where cm.conversation_id = new.conversation_id
    and cm.user_id <> new.sender_id
    and not public.atlas_users_blocked(new.sender_id, cm.user_id);
  return new;
end;
$$;

drop trigger if exists atlas_message_notification on public.messages;
create trigger atlas_message_notification
after insert on public.messages
for each row execute function public.atlas_notify_message_activity();

-- All inserts are performed by trusted database triggers above.
