-- ATLAS security hardening migration
-- Date: 2026-12-19
-- Purpose: prevent a follow-request recipient from changing the identity
-- of the requester while accepting/rejecting a request.
-- Safe to run more than once.

create or replace function public.guard_atlas_follow_identity()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  if new.follower_id is distinct from old.follower_id
     or new.following_id is distinct from old.following_id then
    raise exception 'ATLAS: follow relationship identities are immutable';
  end if;

  return new;
end;
$$;

drop trigger if exists atlas_guard_follow_identity on public.follows;
create trigger atlas_guard_follow_identity
before update on public.follows
for each row
execute function public.guard_atlas_follow_identity();

comment on function public.guard_atlas_follow_identity() is
  'ATLAS security: prevents changing either user ID on an existing follow relationship; status updates remain available to the followed user under RLS.';
