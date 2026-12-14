-- Adds the consent fields required by docs/data_dictionary.md to the profile table.
-- Run once in the development project after 001_demo.sql. Synthetic data only.
alter table public.mother_profiles
  add column if not exists consent_version text,
  add column if not exists consent_at timestamptz;
