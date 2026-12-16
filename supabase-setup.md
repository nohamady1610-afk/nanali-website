# Activate Nanali's Supabase backend

The live website uses Supabase project `sqsdctvnihpkxowuujwx`. The dashboard currently reports **Healthy**, and the listings table and access policies already exist. It shows **No migrations**, meaning the current database setup is not tracked as a migration.

## What the SQL migration changes

Review `supabase-schema.sql` before running it. It adds the missing `source_url` and `rights_confirmed` fields, keeps the existing `expired` status, adds `archived`, and preserves the current property/car/furniture/parts categories.

The migration replaces the named listing policies with equivalent owner and admin access rules, and restricts new submissions to the owner with rights confirmed and a `draft` or `pending_review` status. Users cannot approve their own listings. Visitors can read published listings and images; owners can write only to their own image folder.

Published listings become hidden from public queries exactly 21 days after creation. Supabase Cron runs an archive job every 15 minutes so the database status also changes to `archived`. The project's `pg_cron` extension is enabled. For a new project, enable it in Integrations → Cron before running this migration; the migration creates or updates the schedule.

## Apply and finish setup

1. Open the Nanali project in Supabase and verify it still reports **Healthy**.
2. Review `supabase-schema.sql`; running it changes schema and row-level and storage access policies, then creates or updates the scheduled expiry job. The extension must already be enabled.
3. Confirm `pg_cron` is enabled in Integrations → Cron, then run the SQL in SQL Editor. Supabase's Cron system is built on `pg_cron`; see the [official Supabase Cron guide](https://supabase.com/docs/guides/cron) and [installation instructions](https://supabase.com/docs/guides/cron/install).
4. In Authentication → URL Configuration, set Site URL and redirect URL to `https://nohamady1610-afk.github.io/nanali-website/`.
5. In Authentication → Users, assign `app_metadata.role = admin` to the trusted administrator account. Do not use editable user metadata for admin access. Never put service-role keys in browser code.
6. Email confirmation is enabled. Configure a trusted SMTP provider before inviting users.
7. Test with a new account: confirm email, submit a listing, upload photos, approve it in `admin.html`, and confirm the public listing works. The Cron dashboard should show the `nanali-expire-listings` job. Remove test data afterward.

## Domain

The current site is hosted on GitHub Pages. To use `nanaly.com` or `nanaly.org`, register/own the domain and configure it in GitHub Pages and Supabase redirects. Domain ownership and availability have not been confirmed.
