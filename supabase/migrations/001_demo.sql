-- Run once in a NEW development project. Synthetic data only.
begin;
create table public.mother_profiles (
 mother_id uuid primary key references auth.users(id) on delete cascade,
 delivery_date date not null,
 delivery_type text, first_child boolean, feeding_type text,
 support_level text check (support_level in ('always','sometimes','rarely')),
 support_topics text[] not null default '{}',
 created_at timestamptz not null default now()
);
create table public.daily_checkins (
 mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
 checkin_date date not null,
 mood smallint check (mood between 1 and 5),
 energy smallint check (energy between 1 and 5),
 sleep_hours numeric check (sleep_hours between 0 and 24),
 stress smallint check (stress between 1 and 5),
 loneliness smallint check (loneliness between 1 and 5),
 pain smallint check (pain between 0 and 10),
 created_at timestamptz not null default now(),
 primary key (mother_id,checkin_date)
);
alter table public.mother_profiles enable row level security;
alter table public.daily_checkins enable row level security;
revoke all on public.mother_profiles, public.daily_checkins from public, anon, authenticated;
grant select,insert,update on public.mother_profiles, public.daily_checkins to authenticated;
create policy profile_own on public.mother_profiles for all to authenticated using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);
create policy checkin_own on public.daily_checkins for all to authenticated using ((select auth.uid()) = mother_id) with check ((select auth.uid()) = mother_id);
commit;
