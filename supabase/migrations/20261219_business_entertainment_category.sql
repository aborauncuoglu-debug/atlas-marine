-- Add local entertainment venues and events to the ATLAS business directory.
alter table public.business_listings
  drop constraint if exists business_listings_category_check;
alter table public.business_listings
  add constraint business_listings_category_check
  check (category in ('marina','service','fuel','chandlery','food','tourism','entertainment'));
