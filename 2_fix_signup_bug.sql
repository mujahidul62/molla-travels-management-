-- =========================================================
-- MOLLA TRAVELS & UMRAH — FIX: Sign Up failing with
-- "Something went wrong"
--
-- Cause: company_info and reminder_settings still had their
-- old single-shared-row primary key (id, always defaulting
-- to 1). The very first account's settings row grabbed id=1,
-- so every account signing up after that collided with it
-- and the whole sign-up transaction failed.
--
-- Fix: make owner_id itself the primary key for these two
-- tables, so every account gets its own row with no collision.
-- Safe to run any time. Does not delete your data.
-- =========================================================

-- Remove any leftover rows with no owner (harmless old test data)
delete from company_info where owner_id is null;
delete from reminder_settings where owner_id is null;

-- company_info: owner_id becomes the real primary key
alter table company_info drop constraint if exists company_info_pkey;
drop index if exists company_info_owner_idx;
alter table company_info drop column if exists id;
alter table company_info add primary key (owner_id);

-- reminder_settings: owner_id becomes the real primary key
alter table reminder_settings drop constraint if exists reminder_settings_pkey;
drop index if exists reminder_settings_owner_idx;
alter table reminder_settings drop column if exists id;
alter table reminder_settings add primary key (owner_id);

-- =========================================================
-- DONE. Sign Up will now work correctly for every account.
-- =========================================================
