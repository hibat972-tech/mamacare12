-- Run after 001, 003 and 004. Fictional development data only.
-- Stores the result of an EPDS screening for the signed-in mother.
-- Only the total score and the safety flags are stored, not the individual answers.
-- No cut-off is stored: it stays unset until a specialist approves one.
begin;

create table public.epds_screenings (
 screening_id bigint generated always as identity primary key,
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 screened_at timestamptz not null default now(),
 total_score smallint not null check (total_score between 0 and 30),
 item10_flag boolean not null,
 safety_mode boolean not null
);
create index epds_screenings_mother_time on public.epds_screenings (mother_id, screened_at desc);

alter table public.epds_screenings enable row level security;
revoke all on public.epds_screenings from public, anon, authenticated;
-- Insert and read own rows only; rows are never edited (a new screening is a new row).
grant select, insert on public.epds_screenings to authenticated;
create policy epds_own on public.epds_screenings for all to authenticated
 using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);

commit;
