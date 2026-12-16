# Activate Nanali's Supabase backend

The live website is connected to Supabase project `sqsdctvnihpkxowuujwx`. Public checks confirm email sign-up is enabled and published rows can be read. The Supabase dashboard currently reports the project as **Unhealthy** and shows **No migrations**, so database setup is not confirmed.

## Migration contents

`supabase-schema.sql` creates or updates the listings table; enables row-level security; lets visitors read only published listings; lets users manage their own listings; restricts approval and listing management to an admin role; configures the listing image bucket; and adds an admin-only 21-day expiration function. New listings enter `pending_review` until an admin approves them. The script is designed to be rerun.

Public image viewing is enabled because published listings need their photos to load. Upload, update, and delete policies restrict writes to the signed-in user's own folder.

## Apply the migration

1. Open the Nanali project in Supabase and check why its status is unhealthy before proceeding.
2. Review `supabase-schema.sql` in this repository branch.
3. Paste and run it in SQL Editor. It updates database schema, storage bucket settings, and row-level-security policies.
4. In Authentication → URL Configuration, set the Site URL and redirect URL to `https://nohamady1610-afk.github.io/nanali-website/`.
5. In Authentication → Users, set `app_metadata` role to `admin` for the trusted administrator account. Do not set this in editable user metadata. Do not put service-role keys in the browser.
6. Confirm email sign-up and a trusted SMTP provider. Email confirmation is currently enabled; configure SMTP before inviting users.
7. Test with a new account: confirm email, sign in, submit a test listing, upload photos, approve it in `admin.html`, then verify it appears publicly. Remove test data afterward.

## Domain

The current deployment uses GitHub Pages. To use `nanaly.com` or `nanaly.org`, register/own the chosen domain and configure it in GitHub Pages and Supabase redirect settings. Neither domain's ownership or availability has been confirmed.
