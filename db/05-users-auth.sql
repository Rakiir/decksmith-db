-- USERS: support login with email/password and with Google --
--
-- 1. Accounts created through Google sign-in have no password, so password_hash may be NULL.
-- 2. google_sub stores Google's stable account id ("sub" claim) for Google sign-in.
-- 3. Emails are matched case-insensitively, so two accounts cannot differ only by case.
--
-- Safe to run on a database created from 01-04.

ALTER TABLE users ALTER COLUMN password_hash DROP NOT NULL;

ALTER TABLE users ADD COLUMN IF NOT EXISTS google_sub TEXT;
ALTER TABLE users DROP CONSTRAINT IF EXISTS users_google_sub_key;
ALTER TABLE users ADD CONSTRAINT users_google_sub_key UNIQUE (google_sub);

CREATE UNIQUE INDEX IF NOT EXISTS users_email_lower_key ON users (LOWER(email));

ALTER TABLE users DROP CONSTRAINT IF EXISTS users_has_login;
ALTER TABLE users ADD CONSTRAINT users_has_login
    CHECK (password_hash IS NOT NULL OR google_sub IS NOT NULL);
