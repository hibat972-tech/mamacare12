-- DEVELOPMENT ONLY. Run once after 001, 003 and 004. No real participant data.
begin;
alter table public.mother_profiles add column if not exists demo_research_opt_in boolean not null default false;
alter table public.daily_checkins
  add column if not exists available_minutes smallint check (available_minutes between 0 and 120),
  add column if not exists support_now boolean,
  add column if not exists preferred_type text check (preferred_type in ('any','informational','actionable')),
  add column if not exists focus_topic text check (focus_topic in ('sleep','stress','loneliness','physical_recovery','baby_care','feeding'));
alter table public.recommendation_history
  add column if not exists exposure_day date,
  add column if not exists content_version text,
  add column if not exists model_version text,
  add column if not exists feature_version text,
  add column if not exists catalogue_hash text,
  add column if not exists displayed_language text check (displayed_language in ('ar','en')),
  add column if not exists ranking_score double precision,
  add column if not exists baseline_score double precision,
  add column if not exists feature_snapshot jsonb check (feature_snapshot is null or jsonb_typeof(feature_snapshot) = 'object'),
  add column if not exists demo_research_at_show boolean not null default false;
-- Old rows have NULL exposure_day and are preserved.
create unique index if not exists rec_exposure_version_unique
 on public.recommendation_history(mother_id, exposure_day, recommendation_id, content_version);
-- Ensure a caller cannot associate feedback with another account's exposure.
drop policy if exists feedback_own on public.recommendation_feedback;
create policy feedback_own on public.recommendation_feedback for all to authenticated
 using ((select auth.uid()) = mother_id)
 with check ((select auth.uid()) = mother_id
   and exists (select 1 from public.recommendation_history h
      where h.history_id = recommendation_feedback.history_id and h.mother_id = (select auth.uid())));
-- Existing history RLS continues to restrict history to the current user.
-- History UPDATE is not granted to authenticated. Snapshots are first-exposure
-- records, NOT a trustworthy production research log (clients can insert own rows).
create or replace function public.demo_feedback_touch() returns trigger
language plpgsql set search_path = '' as $$
begin new.rated_at := now(); return new; end;
$$;
drop trigger if exists demo_feedback_timestamp on public.recommendation_feedback;
create trigger demo_feedback_timestamp before update on public.recommendation_feedback
for each row execute function public.demo_feedback_touch();
commit;
