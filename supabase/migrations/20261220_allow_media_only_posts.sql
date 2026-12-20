-- Allow photo/video posts without a caption while keeping text-only posts non-empty.
ALTER TABLE public.posts DROP CONSTRAINT IF EXISTS posts_body_check;
ALTER TABLE public.posts
  ADD CONSTRAINT posts_body_check
  CHECK (
    (char_length(body) BETWEEN 1 AND 5000)
    OR media_url IS NOT NULL
    OR cardinality(media_urls) > 0
  );
