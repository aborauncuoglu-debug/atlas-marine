-- Keep SECURITY DEFINER authorization helpers outside the exposed public API schema.
create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

alter function public.atlas_profile_is_private(uuid) set schema private;
alter function public.atlas_users_blocked(uuid, uuid) set schema private;
alter function public.is_atlas_admin() set schema private;
alter function public.is_atlas_conversation_creator(uuid) set schema private;
alter function public.is_atlas_conversation_member(uuid) set schema private;

revoke all on function private.atlas_profile_is_private(uuid) from public, anon;
grant execute on function private.atlas_profile_is_private(uuid) to authenticated;
revoke all on function private.atlas_users_blocked(uuid, uuid) from public, anon;
grant execute on function private.atlas_users_blocked(uuid, uuid) to authenticated;
revoke all on function private.is_atlas_admin() from public, anon;
grant execute on function private.is_atlas_admin() to authenticated;
revoke all on function private.is_atlas_conversation_creator(uuid) from public, anon;
grant execute on function private.is_atlas_conversation_creator(uuid) to authenticated;
revoke all on function private.is_atlas_conversation_member(uuid) from public, anon;
grant execute on function private.is_atlas_conversation_member(uuid) to authenticated;
