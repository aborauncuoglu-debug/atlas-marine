-- ATLAS Stories: 24-hour stories with private media storage.
create table if not exists public.stories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  media_path text not null,
  media_type text not null check (media_type in ('image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','video/quicktime')),
  caption text not null default '' check (char_length(caption) <= 500),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '24 hours'),
  constraint stories_media_path_owner check (split_part(media_path,'/',1) = user_id::text)
);
create index if not exists stories_active_created_idx on public.stories(expires_at, created_at);
create index if not exists stories_user_active_idx on public.stories(user_id, expires_at);

create or replace function public.set_atlas_story_expiry()
returns trigger language plpgsql set search_path=public
as $$
begin
  new.created_at := now();
  new.expires_at := new.created_at + interval '24 hours';
  return new;
end;
$$;
drop trigger if exists atlas_story_expiry on public.stories;
create trigger atlas_story_expiry before insert on public.stories
for each row execute function public.set_atlas_story_expiry();

alter table public.stories enable row level security;
drop policy if exists "ATLAS stories visible to allowed viewers" on public.stories;
create policy "ATLAS stories visible to allowed viewers" on public.stories
for select to authenticated
using (
  expires_at > now()
  and not exists (
    select 1 from public.user_blocks b
    where (b.blocker_id = auth.uid() and b.blocked_id = stories.user_id)
       or (b.blocker_id = stories.user_id and b.blocked_id = auth.uid())
  )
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
drop policy if exists "ATLAS users create own stories" on public.stories;
create policy "ATLAS users create own stories" on public.stories
for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "ATLAS users delete own stories" on public.stories;
create policy "ATLAS users delete own stories" on public.stories
for delete to authenticated using (auth.uid() = user_id);

-- Private bucket: signed URLs are issued only after the stories RLS query succeeds.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('story-media','story-media',false,20971520,
 array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','video/quicktime'])
on conflict (id) do update set public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;

drop policy if exists "ATLAS story media readable by story viewers" on storage.objects;
create policy "ATLAS story media readable by story viewers" on storage.objects
for select to authenticated using (
  bucket_id='story-media'
  and exists (select 1 from public.stories s where s.media_path=name)
);
drop policy if exists "ATLAS users upload own story media" on storage.objects;
create policy "ATLAS users upload own story media" on storage.objects
for insert to authenticated with check (
  bucket_id='story-media' and (storage.foldername(name))[1]=(select auth.uid())::text
);
drop policy if exists "ATLAS users delete own story media" on storage.objects;
create policy "ATLAS users delete own story media" on storage.objects
for delete to authenticated using (
  bucket_id='story-media' and (storage.foldername(name))[1]=(select auth.uid())::text
);

-- Expired story rows can be purged by a scheduled maintenance job later.
