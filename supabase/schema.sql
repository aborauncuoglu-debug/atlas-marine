-- ATLAS initial Supabase schema
-- Run in Supabase SQL Editor. Uses Supabase Auth (auth.users).

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text not null default 'ATLAS Denizcisi',
  bio text not null default '',
  home_area text,
  selected_marina text,
  interests text[] not null default array['Yelken','Tekne yaşamı','Marinalar','Denizcilik teknolojileri','Seyahat ve keşif','Motoryat','Tekne bakımı']::text[],
  avatar_url text,
  is_private boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint username_format check (username is null or username ~ '^[a-zA-Z0-9_.]{3,24}$')
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 5000),
  media_urls text[] not null default '{}',
  category text,
  area_label text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists posts_created_at_idx on public.posts(created_at desc);
create index if not exists posts_author_created_idx on public.posts(author_id, created_at desc);

create table if not exists public.follows (
  follower_id uuid not null references public.profiles(id) on delete cascade,
  following_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'accepted' check(status in ('pending','accepted')),
  created_at timestamptz not null default now(),
  primary key(follower_id, following_id),
  check(follower_id <> following_id)
);
create index if not exists follows_following_idx on public.follows(following_id, status);

create table if not exists public.post_likes (
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id, post_id)
);

create table if not exists public.saved_posts (
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id, post_id)
);
create index if not exists saved_posts_user_created_idx on public.saved_posts(user_id, created_at desc);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check(char_length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index if not exists comments_post_created_idx on public.comments(post_id, created_at);

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  is_group boolean not null default false,
  title text,
  created_by uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.conversation_members (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key(conversation_id, user_id)
);
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check(char_length(body) between 1 and 5000),
  created_at timestamptz not null default now()
);
create index if not exists messages_conversation_created_idx on public.messages(conversation_id, created_at);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  recipient_id uuid not null references public.profiles(id) on delete cascade,
  actor_id uuid references public.profiles(id) on delete set null,
  kind text not null check(kind in ('follow','follow_request','like','comment','message')),
  post_id uuid references public.posts(id) on delete cascade,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);
create index if not exists notifications_recipient_created_idx on public.notifications(recipient_id, created_at desc);
alter table public.notifications drop constraint if exists notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check check(kind in ('follow','follow_request','like','comment','message'));

create or replace function public.create_profile_for_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, username, display_name)
  values (
    new.id,
    nullif(new.raw_user_meta_data->>'username',''),
    coalesce(nullif(new.raw_user_meta_data->>'display_name',''),'ATLAS Denizcisi')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_atlas on auth.users;
create trigger on_auth_user_created_atlas
after insert on auth.users
for each row execute procedure public.create_profile_for_new_user();

-- Security-definer helpers prevent recursive RLS checks on conversation membership.
create or replace function public.is_atlas_conversation_member(conversation_uuid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.conversation_members cm
    where cm.conversation_id = conversation_uuid
      and cm.user_id = auth.uid()
  );
$$;

create or replace function public.is_atlas_conversation_creator(conversation_uuid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.conversations c
    where c.id = conversation_uuid
      and c.created_by = auth.uid()
  );
$$;

-- Every new conversation automatically includes its creator.
create or replace function public.add_atlas_conversation_creator()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.conversation_members(conversation_id, user_id)
  values (new.id, new.created_by)
  on conflict (conversation_id, user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists atlas_conversation_creator_member on public.conversations;
create trigger atlas_conversation_creator_member
after insert on public.conversations
for each row execute procedure public.add_atlas_conversation_creator();

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.follows enable row level security;
alter table public.posts add column if not exists media_url text;
alter table public.posts add column if not exists media_type text;

alter table public.post_likes enable row level security;
alter table public.saved_posts enable row level security;
alter table public.comments enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;
alter table public.notifications enable row level security;

-- Profiles: public profile fields readable; only owner can modify their profile.
drop policy if exists "Profiles are viewable" on public.profiles;
create policy "Profiles are viewable" on public.profiles for select using (true);
drop policy if exists "Users insert own profile" on public.profiles;
create policy "Users insert own profile" on public.profiles for insert with check (auth.uid() = id);
drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile" on public.profiles for update using (auth.uid() = id) with check (auth.uid() = id);

-- Posts: authenticated members can read; authors own mutations.
drop policy if exists "Authenticated users read posts" on public.posts;
create policy "Authenticated users read posts" on public.posts for select to authenticated using (true);
drop policy if exists "Users create own posts" on public.posts;
create policy "Users create own posts" on public.posts for insert to authenticated with check (auth.uid() = author_id);
drop policy if exists "Authors update own posts" on public.posts;
create policy "Authors update own posts" on public.posts for update to authenticated using (auth.uid() = author_id) with check (auth.uid() = author_id);
drop policy if exists "Authors delete own posts" on public.posts;
create policy "Authors delete own posts" on public.posts for delete to authenticated using (auth.uid() = author_id);

drop policy if exists "Follows visible to members" on public.follows;
create policy "Follows visible to members" on public.follows for select to authenticated using (true);
drop policy if exists "Users follow as themselves" on public.follows;
create policy "Users follow as themselves" on public.follows for insert to authenticated with check (auth.uid() = follower_id);
drop policy if exists "Followers remove own follows" on public.follows;
create policy "Followers remove own follows" on public.follows for delete to authenticated using (auth.uid() = follower_id);
drop policy if exists "Followed users accept requests" on public.follows;
create policy "Followed users accept requests" on public.follows for update to authenticated using (auth.uid() = following_id) with check (auth.uid() = following_id);

drop policy if exists "Likes visible to members" on public.post_likes;
create policy "Likes visible to members" on public.post_likes for select to authenticated using (true);
drop policy if exists "Users like as themselves" on public.post_likes;
create policy "Users like as themselves" on public.post_likes for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users remove own likes" on public.post_likes;
create policy "Users remove own likes" on public.post_likes for delete to authenticated using (auth.uid() = user_id);

drop policy if exists "Users view own saved posts" on public.saved_posts;
create policy "Users view own saved posts" on public.saved_posts for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users save posts as themselves" on public.saved_posts;
create policy "Users save posts as themselves" on public.saved_posts for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users unsave own posts" on public.saved_posts;
create policy "Users unsave own posts" on public.saved_posts for delete to authenticated using (auth.uid() = user_id);

drop policy if exists "Comments visible to members" on public.comments;
create policy "Comments visible to members" on public.comments for select to authenticated using (true);
drop policy if exists "Users comment as themselves" on public.comments;
create policy "Users comment as themselves" on public.comments for insert to authenticated with check (auth.uid() = author_id);
drop policy if exists "Authors update own comments" on public.comments;
create policy "Authors update own comments" on public.comments for update to authenticated using (auth.uid() = author_id) with check (auth.uid() = author_id);
drop policy if exists "Authors delete own comments" on public.comments;
create policy "Authors delete own comments" on public.comments for delete to authenticated using (auth.uid() = author_id);

drop policy if exists "Members view conversations" on public.conversations;
create policy "Members view conversations" on public.conversations for select to authenticated
using (public.is_atlas_conversation_member(id));
drop policy if exists "Users create conversations" on public.conversations;
create policy "Users create conversations" on public.conversations for insert to authenticated with check (auth.uid() = created_by);

drop policy if exists "Members view membership" on public.conversation_members;
create policy "Members view membership" on public.conversation_members for select to authenticated
using (public.is_atlas_conversation_member(conversation_id));
drop policy if exists "Conversation creator adds members" on public.conversation_members;
create policy "Conversation creator adds members" on public.conversation_members for insert to authenticated
with check (public.is_atlas_conversation_creator(conversation_id));

drop policy if exists "Members read messages" on public.messages;
create policy "Members read messages" on public.messages for select to authenticated
using (public.is_atlas_conversation_member(conversation_id));
drop policy if exists "Members send messages as themselves" on public.messages;
create policy "Members send messages as themselves" on public.messages for insert to authenticated
with check (auth.uid() = sender_id and public.is_atlas_conversation_member(conversation_id));

drop policy if exists "Users read own notifications" on public.notifications;
create policy "Users read own notifications" on public.notifications for select to authenticated using (auth.uid() = recipient_id);
drop policy if exists "Users mark own notifications read" on public.notifications;
create policy "Users mark own notifications read" on public.notifications for update to authenticated using (auth.uid() = recipient_id) with check (auth.uid() = recipient_id);
drop policy if exists "Users create notifications as actors" on public.notifications;
create policy "Users create notifications as actors" on public.notifications for insert to authenticated with check (auth.uid() = actor_id);

-- IMPORTANT: Never put a Supabase service_role key in browser code.


-- ATLAS public post media storage (photos and short videos).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('post-media', 'post-media', true, 20971520, array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm'])
on conflict (id) do update set public = true, file_size_limit = 20971520, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "ATLAS post media is publicly readable" on storage.objects;
create policy "ATLAS post media is publicly readable"
on storage.objects for select
using (bucket_id = 'post-media');

drop policy if exists "ATLAS users upload own post media" on storage.objects;
create policy "ATLAS users upload own post media"
on storage.objects for insert to authenticated
with check (bucket_id = 'post-media' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "ATLAS users delete own post media" on storage.objects;
create policy "ATLAS users delete own post media"
on storage.objects for delete to authenticated
using (bucket_id = 'post-media' and (storage.foldername(name))[1] = auth.uid()::text);

-- Enable Supabase Realtime for direct message inserts (safe to re-run).
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'messages'
  ) then
    alter publication supabase_realtime add table public.messages;
  end if;
end
$$;
