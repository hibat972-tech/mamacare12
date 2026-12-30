-- Fictional-development data only. Run after 001,003,004,005,006.
begin;
create table if not exists public.baby_profiles (
  mother_id uuid primary key references public.mother_profiles(mother_id) on delete cascade,
  sex text not null default 'unknown' check (sex in ('male','female','unknown')),
  birth_term text not null default 'unknown' check (birth_term in ('term','preterm','unknown')),
  feeding text not null default 'unknown' check (feeding in ('breast','formula','mixed','unknown')),
  formula_name text check (char_length(formula_name)<=100),
  formula_type text check (char_length(formula_type)<=100)
);
create table if not exists public.baby_events (
  id bigint generated always as identity primary key,
  mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
  kind text not null check (kind in ('feed','sleep','diaper','weight','temperature')),
  event_at timestamptz not null,
  end_at timestamptz,
  feed_method text check (feed_method in ('breast','expressed','formula')),
  amount_ml numeric check (amount_ml > 0),
  duration_minutes integer check (duration_minutes > 0),
  diaper_type text check (diaper_type in ('wet','dirty','both')),
  weight_kg numeric check (weight_kg > 0 and weight_kg <= 100),
  temperature_c numeric check (temperature_c between 25 and 50),
  note text check (char_length(note)<=500),
  check (end_at is null or (kind='sleep' and end_at>event_at)),
  check (kind <> 'feed' or (feed_method is not null and
    ((feed_method='breast' and amount_ml is null) or (feed_method in ('expressed','formula') and amount_ml is not null)))),
  check (kind <> 'diaper' or diaper_type is not null),
  check (kind <> 'weight' or weight_kg is not null),
  check (kind <> 'temperature' or temperature_c is not null)
);
create unique index if not exists baby_one_running_sleep on public.baby_events(mother_id) where kind='sleep' and end_at is null;
create index if not exists baby_event_owner_time on public.baby_events(mother_id,event_at desc);
create table if not exists public.baby_reminders (
  id bigint generated always as identity primary key,
  mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
  kind text not null check (kind in ('vaccine','medicine','appointment','other')),
  label text not null check (char_length(btrim(label)) between 1 and 120),
  scheduled_at timestamptz not null,
  instructions text check (char_length(instructions)<=500),
  completed_at timestamptz
);
create index if not exists baby_reminder_owner_time on public.baby_reminders(mother_id,scheduled_at);
create table if not exists public.baby_vaccine_records (
  mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
  dose_code text not null check (char_length(dose_code)<=80),
  received_date date not null,
  primary key(mother_id,dose_code)
);
create table if not exists public.private_journal (
  mother_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
  entry_date date not null,
  day_text text not null default '' check (char_length(day_text)<=4000),
  happy_text text not null default '' check (char_length(happy_text)<=4000),
  hard_text text not null default '' check (char_length(hard_text)<=4000),
  tomorrow_text text not null default '' check (char_length(tomorrow_text)<=4000),
  primary key(mother_id,entry_date)
);
-- Each table is private to the authenticated owner of a demo profile.
do $$
declare tbl text;
begin
  foreach tbl in array array['baby_profiles','baby_events','baby_reminders','baby_vaccine_records','private_journal']
  loop
    execute format('alter table public.%I enable row level security',tbl);
    execute format('revoke all on public.%I from public,anon,authenticated',tbl);
    execute format('grant select,insert,update,delete on public.%I to authenticated',tbl);
    execute format('drop policy if exists family_owner on public.%I',tbl);
    execute format('create policy family_owner on public.%I for all to authenticated using ((select auth.uid())=mother_id and exists (select 1 from public.mother_profiles p where p.mother_id=(select auth.uid()) and p.consent_version=''dev-0'')) with check ((select auth.uid())=mother_id and exists (select 1 from public.mother_profiles p where p.mother_id=(select auth.uid()) and p.consent_version=''dev-0''))',tbl);
  end loop;
end $$;
grant usage,select on sequence public.baby_events_id_seq,public.baby_reminders_id_seq to authenticated;
commit;
