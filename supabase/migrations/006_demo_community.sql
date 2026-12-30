-- One shared fictional-development community. Never enable for real users until
-- moderation, reporting, privacy and research safeguards are reviewed.
begin;
create table if not exists public.demo_community_posts (
  post_id bigint generated always as identity primary key,
  author_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
  parent_id bigint references public.demo_community_posts(post_id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 600),
  status text not null default 'pending' check (status in ('pending','approved','hidden','rejected')),
  created_at timestamptz not null default now()
);
create index if not exists demo_community_parent_idx on public.demo_community_posts(parent_id, created_at desc);
create table if not exists public.demo_community_reports (
  post_id bigint not null references public.demo_community_posts(post_id) on delete cascade,
  reporter_id uuid not null references public.mother_profiles(mother_id) on delete cascade,
  reason text not null check (reason in ('privacy','unsafe','harassment','spam','other')),
  created_at timestamptz not null default now(),
  primary key (post_id, reporter_id)
);
alter table public.demo_community_posts enable row level security;
alter table public.demo_community_reports enable row level security;
revoke all on public.demo_community_posts, public.demo_community_reports from public, anon, authenticated;
-- No direct client policies: the following vetted RPCs are the only client interface.
create or replace function public.demo_community_member() returns uuid
language plpgsql stable security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null or not exists (select 1 from public.mother_profiles p where p.mother_id=uid and p.consent_version='dev-0') then
    raise exception 'Demo account required' using errcode='42501';
  end if;
  return uid;
end;
$$;

create or replace function public.demo_community_feed(p_parent bigint default null, p_before bigint default null)
returns table (post_id bigint, parent_id bigint, body text, created_at timestamptz, status text, is_mine boolean, reply_count bigint)
language plpgsql stable security definer set search_path = '' as $$
declare uid uuid := public.demo_community_member();
begin
  if p_parent is not null and not exists (
    select 1 from public.demo_community_posts x where x.post_id=p_parent and x.parent_id is null
      and (x.status='approved' or (x.author_id=uid and x.status='pending'))
      and not exists (select 1 from public.demo_community_reports r where r.post_id=x.post_id and r.reporter_id=uid)
  ) then raise exception 'Thread not found' using errcode='42501'; end if;
  return query select p.post_id,p.parent_id,p.body,p.created_at,p.status,p.author_id=uid,
    (select count(*) from public.demo_community_posts c where c.parent_id=p.post_id
       and (c.status='approved' or (c.author_id=uid and c.status='pending'))
       and not exists (select 1 from public.demo_community_reports r where r.post_id=c.post_id and r.reporter_id=uid))
  from public.demo_community_posts p
  where p.parent_id is not distinct from p_parent
    and (p.status='approved' or (p.author_id=uid and p.status in ('pending','rejected','hidden')))
    and (p_before is null or p.post_id < p_before)
    and not exists (select 1 from public.demo_community_reports r where r.post_id=p.post_id and r.reporter_id=uid)
  order by p.post_id desc limit 40;
end;
$$;

create or replace function public.demo_community_publish(p_body text, p_parent bigint default null)
returns bigint language plpgsql security definer set search_path = '' as $$
declare uid uuid := public.demo_community_member(); new_id bigint;
begin
  p_body := btrim(p_body);
  if p_body is null or char_length(p_body) not between 1 and 600 then
    raise exception 'Message must contain 1 to 600 characters';
  end if;
  -- Basic guard only: human moderation is still required.
  if p_body ~* '(https?://|www[.]|[[:alnum:]._%+-]+@[[:alnum:].-]+[.][[:alpha:]]{2,}|[0-9][0-9 ()+.-]{6,}[0-9])' then
    raise exception 'Links or contact information are not allowed';
  end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(uid::text, 0));
  if (select count(*) from public.demo_community_posts x where x.author_id=uid and x.created_at > now() - interval '1 hour') >= 6 then
    raise exception 'Posting limit reached; try later';
  end if;
  if p_parent is not null and not exists (select 1 from public.demo_community_posts x
    where x.post_id=p_parent and x.parent_id is null and x.status='approved'
    and not exists (select 1 from public.demo_community_reports r where r.post_id=x.post_id and r.reporter_id=uid)) then
    raise exception 'Only approved threads accept replies';
  end if;
  insert into public.demo_community_posts(author_id,parent_id,body) values(uid,p_parent,p_body)
  returning post_id into new_id;
  return new_id;
end;
$$;

create or replace function public.demo_community_report(p_post bigint, p_reason text)
returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := public.demo_community_member();
begin
 if p_reason not in ('privacy','unsafe','harassment','spam','other') or p_reason is null then raise exception 'Invalid report'; end if;
 if not exists(select 1 from public.demo_community_posts x where x.post_id=p_post and x.status='approved' and x.author_id<>uid) then
   raise exception 'Post not found';
 end if;
 insert into public.demo_community_reports(post_id,reporter_id,reason) values(p_post,uid,p_reason)
 on conflict(post_id,reporter_id) do nothing;
end;
$$;

create or replace function public.demo_community_delete(p_post bigint)
returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := public.demo_community_member();
begin
 delete from public.demo_community_posts x where x.post_id=p_post and x.author_id=uid;
end;
$$;
-- Users see only a generic identity and whether the message is theirs.
-- No UUID, name, email, profile, check-in, or research data is exposed.
revoke execute on function public.demo_community_member() from public, anon, authenticated;
revoke execute on function public.demo_community_feed(bigint,bigint), public.demo_community_publish(text,bigint),
 public.demo_community_report(bigint,text), public.demo_community_delete(bigint) from public, anon, authenticated;
grant execute on function public.demo_community_feed(bigint,bigint), public.demo_community_publish(text,bigint),
 public.demo_community_report(bigint,text), public.demo_community_delete(bigint) to authenticated;
commit;
