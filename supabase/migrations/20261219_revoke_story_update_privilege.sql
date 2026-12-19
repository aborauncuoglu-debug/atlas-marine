-- Story records are immutable after creation; owners may only delete them.
revoke update on public.stories from authenticated;
