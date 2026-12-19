# ATLAS pre-release checklist

## Current prototype status
- [x] Responsive social-feed shell
- [x] Main navigation: Feed, Explore, Nearby, Messages, Profile
- [x] Demo post creation in current browser session
- [x] Demo like interaction
- [x] PWA manifest and icon
- [x] Basic service-worker app-shell cache
- [x] GitHub Pages deployment workflow

## Required before inviting public users
- [ ] Configure GitHub Pages deployment and verify HTTPS URL
- [x] Add Supabase Auth frontend flows for signup, login, logout and password reset (requires project credentials and live testing)
- [x] Prepare initial Supabase PostgreSQL schema and starter RLS policies (deployment and security review still required)
- [ ] Create Supabase project, apply schema and verify server-side authorization
- [ ] Persist posts, comments and follows on server
- [x] Add profile editing and persistence against Supabase profiles table (requires live project testing)
- [ ] Add secure photo/video storage and upload limits
- [ ] Implement direct/group messaging and abuse reporting
- [ ] Implement moderation, blocking, rate limits and spam controls
- [ ] Add privacy policy, terms, community rules and contact channel
- [ ] Add consent-based location and marina selection
- [ ] Test Android/iOS browsers, accessibility, performance and security
- [ ] Configure backups, monitoring and error reporting

## Latest engineering notes
- Added conversation membership helper functions with security-definer checks.
- Added browser-safe Supabase configuration template and email authentication UI; project URL/key still need to be supplied.
- Added Supabase-backed profile editing for display name, username, bio, home area and selected marina.
- Added user blocking and reporting tables with starter RLS policies.
- New conversations automatically add their creator as a member.
- Added Turkish Supabase setup guide (`SUPABASE_SETUP_TR.md`).

## Important
The current repository is a front-end demonstration, not a production social network. Do not collect sensitive personal data or invite the public to rely on account, messaging, location or media features until the corresponding backend and safety controls are implemented and tested.
