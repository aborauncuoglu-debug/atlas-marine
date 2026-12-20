create policy "ATLAS users can view their complete story archive"
on public.stories
for select
to authenticated
using (user_id = (select auth.uid()));

create policy "ATLAS users can read their archived story media"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'story-media'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (
    select 1
    from public.stories s
    where s.media_path = objects.name
      and s.user_id = (select auth.uid())
  )
);
