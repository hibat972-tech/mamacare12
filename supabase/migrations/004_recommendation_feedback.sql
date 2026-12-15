-- Run once in the development project (after 001_demo.sql). Fictional data only.
-- Records which suggestion was shown to a mother and her feedback about it.
-- The EPDS and safety tables stay in 002_recommendations_DRAFT.sql (specialist review needed).
begin;

-- Which catalog item was shown to a mother (the catalog itself stays in catalog/recommendations_seed.csv).
create table public.recommendation_history (
 history_id bigint generated always as identity primary key,
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 recommendation_id text not null,
 shown_at timestamptz not null default now(),
 rank smallint,
 reason_text text,
 engine_version text
);
create index recommendation_history_mother_shown on public.recommendation_history (mother_id, shown_at desc);

create table public.recommendation_feedback (
 history_id bigint primary key references public.recommendation_history(history_id) on delete cascade,
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 tried boolean,
 helpful smallint check (helpful between 1 and 5),
 suitable boolean,
 reason text,
 rated_at timestamptz not null default now()
);

alter table public.recommendation_history enable row level security;
alter table public.recommendation_feedback enable row level security;

revoke all on public.recommendation_history, public.recommendation_feedback from public, anon, authenticated;
grant select, insert on public.recommendation_history to authenticated;
grant select, insert, update on public.recommendation_feedback to authenticated;

-- Own rows only.
create policy history_own on public.recommendation_history for all to authenticated
 using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);
create policy feedback_own on public.recommendation_feedback for all to authenticated
 using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);

commit;
