-- GROUPS (step 8b of "more fun"; the user's choice instead of school
-- leagues, so adults can play too). Anyone makes a group (a class, a
-- school, a family, a coaching batch, an office…) and shares its 6-letter
-- join code. Each group has its own weekly leaderboard (XP since Monday,
-- India time, from xp_events like the leagues in leagues.sql).
-- Only first name + last initial, class, streak and XP are ever shown.
-- Errors are short keys ('group:not_found' …); the app shows the message.

create table if not exists public.study_groups (
  id bigint generated always as identity primary key,
  name text not null check (char_length(name) between 2 and 40),
  code text not null unique,
  owner_id uuid references auth.users (id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.group_members (
  group_id bigint not null references public.study_groups (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  joined_at timestamptz not null default now(),
  primary key (group_id, user_id)
);
create index if not exists group_members_user_idx
  on public.group_members (user_id);
create index if not exists study_groups_owner_idx
  on public.study_groups (owner_id);

alter table public.study_groups enable row level security;
alter table public.group_members enable row level security;
-- No policies: only the functions below read or write them.
revoke all on public.study_groups from anon, authenticated;
revoke all on public.group_members from anon, authenticated;

-- Your groups, newest first.
create or replace function public.my_groups()
returns table (id bigint, name text, code text, members int, is_owner boolean)
language sql
stable
security definer
set search_path = ''
as $$
  select g.id, g.name, g.code,
         (select count(*)::int from public.group_members x
           where x.group_id = g.id),
         g.owner_id = auth.uid()
    from public.group_members m
    join public.study_groups g on g.id = m.group_id
   where m.user_id = auth.uid()
   order by m.joined_at desc
$$;

-- Makes a group with a new join code; you are its first member.
create or replace function public.create_group(p_name text)
returns table (id bigint, name text, code text, members int, is_owner boolean)
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  clean text := btrim(regexp_replace(coalesce(p_name, ''), '\s+', ' ', 'g'));
  new_code text;
  gid bigint;
begin
  if uid is null then
    raise exception 'group:login';
  end if;
  if char_length(clean) < 2 or char_length(clean) > 40 then
    raise exception 'group:name';
  end if;
  if (select count(*) from public.group_members m where m.user_id = uid) >= 10 then
    raise exception 'group:too_many';
  end if;
  if (select count(*) from public.study_groups g
       where g.owner_id = uid and g.created_at > now() - interval '1 day') >= 5 then
    raise exception 'group:too_many_today';
  end if;
  loop
    -- No 0/O, 1/I/L or U, so codes are easy to read out and type.
    select string_agg(
             substr('ABCDEFGHJKMNPQRSTVWXYZ23456789',
                    1 + floor(random() * 30)::int, 1), '')
      into new_code
      from generate_series(1, 6);
    exit when not exists (
      select 1 from public.study_groups g where g.code = new_code);
  end loop;
  insert into public.study_groups (name, code, owner_id)
  values (clean, new_code, uid)
  returning study_groups.id into gid;
  insert into public.group_members (group_id, user_id) values (gid, uid);
  return query select * from public.my_groups() g where g.id = gid;
end;
$$;

-- Joins the group with this code (spaces, dashes and case don't matter).
create or replace function public.join_group(p_code text)
returns table (id bigint, name text, code text, members int, is_owner boolean)
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  clean text := upper(regexp_replace(coalesce(p_code, ''), '[^A-Za-z0-9]', '', 'g'));
  gid bigint;
begin
  if uid is null then
    raise exception 'group:login';
  end if;
  select g.id into gid from public.study_groups g where g.code = clean;
  if gid is null then
    raise exception 'group:not_found';
  end if;
  if not exists (select 1 from public.group_members m
                  where m.group_id = gid and m.user_id = uid) then
    if (select count(*) from public.group_members m where m.user_id = uid) >= 10 then
      raise exception 'group:too_many';
    end if;
    perform pg_advisory_xact_lock(gid);
    if (select count(*) from public.group_members m where m.group_id = gid) >= 200 then
      raise exception 'group:full';
    end if;
    insert into public.group_members (group_id, user_id) values (gid, uid);
  end if;
  return query select * from public.my_groups() g where g.id = gid;
end;
$$;

-- Leaves a group. The last one out deletes it.
create or replace function public.leave_group(p_group bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.group_members m
   where m.group_id = p_group and m.user_id = auth.uid();
  delete from public.study_groups g
   where g.id = p_group
     and not exists (select 1 from public.group_members m
                      where m.group_id = p_group);
end;
$$;

-- This week's board for one of YOUR groups (everyone in it, best first).
create or replace function public.get_group_leaderboard(p_group bigint)
returns table (
  rank int, display_name text, student_class text,
  xp int, streak int, is_me boolean
)
language sql
stable
security definer
set search_path = ''
as $$
  with scores as (
    select p.id, p.name, p.student_class,
           case when p.last_quiz_date >= public.jaknow_today() - 1
                then p.streak_days else 0 end as streak,
           public.league_week_xp(
             p.id, public.league_week_of(public.jaknow_today())) as score
      from public.group_members m
      join public.profiles p on p.id = m.user_id
     where m.group_id = p_group
       and exists (select 1 from public.group_members me
                    where me.group_id = p_group and me.user_id = auth.uid())
  )
  select (rank() over (order by s.score desc))::int,
         public.league_display_name(s.name), s.student_class, s.score,
         s.streak, s.id = auth.uid()
    from scores s
   order by 1, s.name
$$;

revoke execute on function public.my_groups() from public, anon;
revoke execute on function public.create_group(text) from public, anon;
revoke execute on function public.join_group(text) from public, anon;
revoke execute on function public.leave_group(bigint) from public, anon;
revoke execute on function public.get_group_leaderboard(bigint) from public, anon;
grant execute on function public.my_groups() to authenticated;
grant execute on function public.create_group(text) to authenticated;
grant execute on function public.join_group(text) to authenticated;
grant execute on function public.leave_group(bigint) to authenticated;
grant execute on function public.get_group_leaderboard(bigint) to authenticated;
