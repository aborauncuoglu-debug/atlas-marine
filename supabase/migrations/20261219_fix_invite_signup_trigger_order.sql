-- Ensure the profile row exists before recording an invited signup.
-- PostgreSQL fires same-event triggers alphabetically by trigger name.
drop trigger if exists atlas_record_invite_signup_trigger on auth.users;
create trigger zzz_atlas_record_invite_signup_trigger
after insert on auth.users
for each row execute function public.atlas_record_invite_signup();
