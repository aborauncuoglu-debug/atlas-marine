create table if not exists public.atlas_invites (
  id uuid primary key default gen_random_uuid(),
  inviter_id uuid not null references public.profiles(id) on delete cascade,
  invite_code text not null unique check (invite_code ~ '^[A-Z0-9]{8,16}$'),
  max_uses integer not null default 20 check (max_uses between 1 and 100),
  uses integer not null default 0 check (uses >= 0 and uses <= max_uses),
  is_active boolean not null default true,
  expires_at timestamptz not null default (now() + interval '90 days'),
  created_at timestamptz not null default now()
);
create index if not exists atlas_invites_inviter_created_idx
  on public.atlas_invites(inviter_id, created_at desc);

create table if not exists public.atlas_invite_signups (
  id uuid primary key default gen_random_uuid(),
  invite_id uuid not null references public.atlas_invites(id) on delete cascade,
  invited_user_id uuid not null unique references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);
create index if not exists atlas_invite_signups_invite_idx
  on public.atlas_invite_signups(invite_id, created_at desc);

alter table public.atlas_invites enable row level security;
alter table public.atlas_invite_signups enable row level security;

drop policy if exists "Users view own invites" on public.atlas_invites;
create policy "Users view own invites" on public.atlas_invites
for select to authenticated using (inviter_id = (select auth.uid()));

drop policy if exists "Users create own invites" on public.atlas_invites;
create policy "Users create own invites" on public.atlas_invites
for insert to authenticated with check (
  inviter_id = (select auth.uid()) and uses = 0 and is_active = true
);

drop policy if exists "Users view own invite signups" on public.atlas_invite_signups;
create policy "Users view own invite signups" on public.atlas_invite_signups
for select to authenticated using (
  exists (select 1 from public.atlas_invites i
    where i.id = atlas_invite_signups.invite_id and i.inviter_id = (select auth.uid()))
);

create or replace function public.atlas_record_invite_signup()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  matched_invite_id uuid;
  invite_code_value text;
begin
  invite_code_value := upper(coalesce(new.raw_user_meta_data->>'atlas_invite_code',''));
  if invite_code_value = '' then return new; end if;

  update public.atlas_invites
     set uses = uses + 1
   where invite_code = invite_code_value
     and is_active = true
     and expires_at > now()
     and uses < max_uses
  returning id into matched_invite_id;

  if matched_invite_id is not null then
    insert into public.atlas_invite_signups(invite_id, invited_user_id)
    values (matched_invite_id, new.id)
    on conflict (invited_user_id) do nothing;
  end if;
  return new;
end;
$$;
revoke all on function public.atlas_record_invite_signup() from public, anon, authenticated;

drop trigger if exists atlas_record_invite_signup_trigger on auth.users;
create trigger atlas_record_invite_signup_trigger
after insert on auth.users
for each row execute function public.atlas_record_invite_signup();

grant select, insert on public.atlas_invites to authenticated;
grant select on public.atlas_invite_signups to authenticated;
