-- ATLAS group chat membership management.
-- Group creators may rename their group and remove members; members may leave.
alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;

drop policy if exists "ATLAS group creators rename conversations" on public.conversations;
create policy "ATLAS group creators rename conversations"
on public.conversations for update to authenticated
using (created_by = auth.uid() and is_group = true)
with check (created_by = auth.uid() and is_group = true);

drop policy if exists "ATLAS users leave or creators remove group members" on public.conversation_members;
create policy "ATLAS users leave or creators remove group members"
on public.conversation_members for delete to authenticated
using (
  user_id = auth.uid()
  or public.is_atlas_conversation_creator(conversation_id)
);

-- Keep direct-message membership immutable through this policy: the creator-only
-- deletion branch above is limited by the helper, so creators can administer groups.
