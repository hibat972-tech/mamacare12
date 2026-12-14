-- DRAFT - not applied. Needs team review (and specialist review for the EPDS tables) before running.
-- Moves the remaining tables of db/schema.sql to Supabase with Row Level Security.
-- Fictional data only. Run once in the development project, then record it as applied.
begin;

-- Which catalog item was shown to a mother (catalog itself stays in catalog/recommendations_seed.csv).
create table public.recommendation_history (
 history_id bigint generated always as identity primary key,
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 recommendation_id text not null,
 shown_at timestamptz not null default now(),
 rank smallint,
 reason_text text,
 engine_version text
);

create table public.recommendation_feedback (
 history_id bigint primary key references public.recommendation_history(history_id) on delete cascade,
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 tried boolean,
 helpful smallint check (helpful between 1 and 5),
 suitable boolean,
 reason text,
 rated_at timestamptz not null default now()
);

-- Scored answers 0-3 (reverse scoring already applied), same meaning as db/schema.sql.
create table public.epds_responses (
 response_id bigint generated always as identity primary key,
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 answers smallint[] not null check (array_length(answers,1) = 10),
 total_score smallint not null,
 item10_flag boolean not null,
 taken_at timestamptz not null default now()
);

create table public.safety_events (
 event_id bigint generated always as identity primary key,
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 trigger_type text not null check (trigger_type in ('epds_item10','epds_cutoff')),
 action_shown text not null,
 created_at timestamptz not null default now()
);

alter table public.recommendation_history enable row level security;
alter table public.recommendation_feedback enable row level security;
alter table public.epds_responses enable row level security;
alter table public.safety_events enable row level security;

revoke all on public.recommendation_history, public.recommendation_feedback,
              public.epds_responses, public.safety_events from public, anon, authenticated;

-- Own rows only. EPDS answers and safety events are append-only for the client (no update, no delete).
grant select, insert on public.recommendation_history to authenticated;
grant select, insert, update on public.recommendation_feedback to authenticated;
grant select, insert on public.epds_responses to authenticated;
grant select, insert on public.safety_events to authenticated;

create policy history_own on public.recommendation_history for all to authenticated
 using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);
create policy feedback_own on public.recommendation_feedback for all to authenticated
 using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);
create policy epds_own on public.epds_responses for all to authenticated
 using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);
create policy safety_own on public.safety_events for all to authenticated
 using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);

commit;
