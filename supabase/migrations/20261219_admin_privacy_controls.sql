-- ATLAS privacy and administrator moderation
-- Run after schema.sql and moderation.sql.
-- No administrator is granted automatically. Provision an admin only from SQL Editor.

create table if not exists public.atlas_admins (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.atlas_admins enable row level security;

drop policy if exists "Admins can verify own role" on public.atlas_admins;
create policy "Admins can verify own role"
  on public.atlas_admins for select to authenticated
  using (auth.uid() = user_id);

create or replace function public.is_atlas_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.atlas_admins a where a.user_id = auth.uid()
  );
$$;
revoke all on function public.is_atlas_admin() from public;
grant execute on function public.is_atlas_admin() to authenticated;

create or replace function public.atlas_profile_is_private(profile_uuid uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $
  select coalesce((select p.is_private from public.profiles p where p.id = profile_uuid), false);
$;
revoke all on function public.atlas_profile_is_private(uuid) from public;
grant execute on function public.atlas_profile_is_private(uuid) to authenticated;

-- Private profiles and their posts are visible only to the owner and accepted followers.
drop policy if exists "Profiles are viewable" on public.profiles;
create policy "Profiles are viewable"
  on public.profiles for select to authenticated
  using (
    auth.uid() = id
    or coalesce(is_private, false) = false
    or exists (
      select 1 from public.follows f
      where f.follower_id = auth.uid()
        and f.following_id = profiles.id
        and f.status = 'accepted'
    )
  );

drop policy if exists "Authenticated users read posts" on public.posts;
create policy "Authenticated users read posts"
  on public.posts for select to authenticated
  using (
    not public.atlas_users_blocked(auth.uid(), author_id)
    and (
      auth.uid() = author_id
      or not public.atlas_profile_is_private(author_id)
      or exists (
        select 1 from public.follows f
        where f.follower_id = auth.uid()
          and f.following_id = posts.author_id
          and f.status = 'accepted'
      )
    )
  );

-- Likes and comments inherit post visibility.
drop policy if exists "Likes visible to members" on public.post_likes;
create policy "Likes visible to members"
  on public.post_likes for select to authenticated
  using (exists (select 1 from public.posts p where p.id = post_likes.post_id));

drop policy if exists "Comments visible to members" on public.comments;
create policy "Comments visible to members"
  on public.comments for select to authenticated
  using (exists (select 1 from public.posts p where p.id = comments.post_id));

-- Only explicitly provisioned admins can review or update reports.
drop policy if exists "ATLAS admins read reports" on public.reports;
create policy "ATLAS admins read reports"
  on public.reports for select to authenticated
  using (public.is_atlas_admin());

drop policy if exists "ATLAS admins update reports" on public.reports;
create policy "ATLAS admins update reports"
  on public.reports for update to authenticated
  using (public.is_atlas_admin())
  with check (public.is_atlas_admin());

-- Provisioning example (run manually after creating the intended admin account):
-- insert into public.atlas_admins(user_id)
-- select id from auth.users where email = 'ADMIN_EMAIL_HERE';
