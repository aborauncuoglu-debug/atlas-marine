-- Restore authenticated read access to post tags while retaining RLS policies.
-- Add an index for the author foreign key on business reviews.
grant select on table public.post_tags to authenticated;
create index if not exists business_reviews_author_id_idx
  on public.business_reviews(author_id);
