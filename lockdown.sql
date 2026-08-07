-- ---------------------------------------------------------------------------
-- Kalya lockdown: only signed-in users can read or write.
-- Run this in the Supabase SQL Editor AFTER schema.sql (and seed.sql).
-- Safe to re-run. To go back to open link-sharing, re-run the policies
-- section of schema.sql.
--
-- After running this, three dashboard steps complete the setup:
--   1. Authentication -> Sign In / Up: turn OFF "Allow new users to sign up".
--      (The app also refuses to create users, but turn it off anyway.)
--   2. Authentication -> Users -> Add user -> Create new user: add each
--      family member's email. No password needed - they sign in by link.
--   3. Authentication -> URL Configuration: set Site URL to your deployed
--      address, e.g. https://dulcet-piroshki-ad09d6.netlify.app
--      (otherwise the emailed links redirect to localhost).
-- ---------------------------------------------------------------------------

drop policy if exists wp_settings_open on wp_settings;
drop policy if exists wp_events_open   on wp_events;
drop policy if exists wp_sections_open on wp_sections;
drop policy if exists wp_items_open    on wp_items;

drop policy if exists wp_settings_auth on wp_settings;
drop policy if exists wp_events_auth   on wp_events;
drop policy if exists wp_sections_auth on wp_sections;
drop policy if exists wp_items_auth    on wp_items;

create policy wp_settings_auth on wp_settings for all to authenticated using (true) with check (true);
create policy wp_events_auth   on wp_events   for all to authenticated using (true) with check (true);
create policy wp_sections_auth on wp_sections for all to authenticated using (true) with check (true);
create policy wp_items_auth    on wp_items    for all to authenticated using (true) with check (true);

-- wp_files exists on installs that ran the photos upgrade (or a newer schema.sql)
do $$
begin
  if to_regclass('public.wp_files') is not null then
    execute 'drop policy if exists wp_files_open on wp_files';
    execute 'drop policy if exists wp_files_auth on wp_files';
    execute 'create policy wp_files_auth on wp_files for all to authenticated using (true) with check (true)';
  end if;
end $$;
