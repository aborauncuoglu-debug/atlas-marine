alter table public.profiles
  add column if not exists vessel_name text,
  add column if not exists vessel_type text,
  add column if not exists vessel_make_model text,
  add column if not exists vessel_length_m numeric(6,2),
  add column if not exists vessel_home_port text;

alter table public.profiles
  add constraint profiles_vessel_length_m_check
  check (vessel_length_m is null or vessel_length_m between 1 and 300);

create table if not exists public.voyage_log (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  vessel_name text,
  departure text not null check (char_length(trim(departure)) between 2 and 120),
  destination text not null check (char_length(trim(destination)) between 2 and 120),
  departed_at timestamptz not null default now(),
  arrived_at timestamptz,
  distance_nm numeric(8,2) check (distance_nm is null or distance_nm between 0 and 100000),
  notes text not null default '' check (char_length(notes) <= 3000),
  created_at timestamptz not null default now(),
  constraint voyage_log_arrival_after_departure check (arrived_at is null or arrived_at >= departed_at)
);
create index if not exists voyage_log_user_departed_idx on public.voyage_log (user_id, departed_at desc);
alter table public.voyage_log enable row level security;
create policy "Users can read own voyage log" on public.voyage_log for select to authenticated using ((select auth.uid()) = user_id);
create policy "Users can create own voyage log" on public.voyage_log for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "Users can update own voyage log" on public.voyage_log for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "Users can delete own voyage log" on public.voyage_log for delete to authenticated using ((select auth.uid()) = user_id);
grant select, insert, update, delete on public.voyage_log to authenticated;
