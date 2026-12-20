alter table public.posts
  add column if not exists location_name text;

comment on column public.posts.location_name is
  'Optional user-provided place label for a post; null means no location was shared.';
