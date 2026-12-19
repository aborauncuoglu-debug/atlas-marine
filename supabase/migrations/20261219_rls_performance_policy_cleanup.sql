-- Improve RLS policy planning by evaluating auth.uid() once per statement.
do $$
declare
  p record;
  stmt text;
begin
  for p in
    select schemaname, tablename, policyname, qual, with_check
    from pg_policies
    where schemaname = 'public'
      and (coalesce(qual,'') like '%auth.uid()%' or coalesce(with_check,'') like '%auth.uid()%')
  loop
    stmt := format('alter policy %I on %I.%I', p.policyname, p.schemaname, p.tablename);
    if p.qual is not null then
      stmt := stmt || format(' using (%s)', replace(p.qual, 'auth.uid()', '(select auth.uid())'));
    end if;
    if p.with_check is not null then
      stmt := stmt || format(' with check (%s)', replace(p.with_check, 'auth.uid()', '(select auth.uid())'));
    end if;
    execute stmt;
  end loop;
end
$$;

-- Combine equivalent permissive policies to avoid duplicate evaluation.
drop policy if exists "Admins moderate business listings" on public.business_listings;
drop policy if exists "Owners edit pending business listings" on public.business_listings;
create policy "Owners or admins update business listings"
on public.business_listings for update to authenticated
using (
  (owner_id = (select auth.uid()) and status = 'pending')
  or (select private.is_atlas_admin())
)
with check (
  (owner_id = (select auth.uid()) and status = 'pending')
  or (select private.is_atlas_admin())
);

drop policy if exists "ATLAS admins read reports" on public.reports;
drop policy if exists "Users read their own reports" on public.reports;
create policy "Reporters or admins read reports"
on public.reports for select to authenticated
using (
  reporter_id = (select auth.uid())
  or (select private.is_atlas_admin())
);
