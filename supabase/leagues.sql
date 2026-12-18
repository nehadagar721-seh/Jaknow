-- WEEKLY LEAGUES + MY CLASS (step 8a of "more fun").
--
-- Every week (Monday to Sunday, India time) each player is in a group of up
-- to 20 players in the same league: 0 Bronze, 1 Silver, 2 Gold, 3 Emerald,
-- 4 Diamond. Players join this week's group the first time they earn XP
-- (a trigger on xp_events) or open the league. When they join, last week's
-- result decides the league:
--   * top of last week's group (with XP) → one league up
--     (top 5, but at most a third of a small group, at least 1),
--   * bottom 5 of a group of 10 or more, or 0 XP last week → one down,
--   * away for a week or more → one down from their last league.
-- Weekly XP comes from xp_events (already kept for the leaderboard).
-- Only first name + last initial, class, streak and XP are ever shown.

create table if not exists public.league_members (
  user_id uuid not null references auth.users (id) on delete cascade,
  week_start date not null,
  tier smallint not null check (tier between 0 and 4),
  group_no int not null,
  primary key (user_id, week_start)
);
create index if not exists league_members_group_idx
  on public.league_members (week_start, tier, group_no);
alter table public.league_members enable row level security;
-- No policies: only the functions below read or write it.
revoke all on public.league_members from anon, authenticated;

-- Monday of the India week that p_day is in.
create or replace function public.league_week_of(p_day date)
returns date
language sql
immutable
set search_path = ''
as $$ select p_day - (extract(isodow from p_day)::int - 1) $$;

-- XP a player earned in the week starting p_week (India time).
create or replace function public.league_week_xp(p_user uuid, p_week date)
returns int
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(sum(e.xp), 0)::int
    from public.xp_events e
   where e.user_id = p_user
     and e.created_at >= (p_week::timestamp at time zone 'Asia/Kolkata')
     and e.created_at < ((p_week + 7)::timestamp at time zone 'Asia/Kolkata')
$$;

-- Puts a player in this week's group (once a week) and returns the row.
create or replace function public.league_join(p_user uuid)
returns public.league_members
language plpgsql
security definer
set search_path = ''
as $$
declare
  w date := public.league_week_of(public.jaknow_today());
  mine public.league_members;
  prev_row public.league_members;
  older smallint;
  last_size int;
  last_xp int;
  last_rank int;
  new_tier int := 0;
  g int;
begin
  select * into mine from public.league_members
   where user_id = p_user and week_start = w;
  if found then
    return mine;
  end if;

  select * into prev_row from public.league_members
   where user_id = p_user and week_start = w - 7;
  if found then
    with grp as (
      select m.user_id, public.league_week_xp(m.user_id, prev_row.week_start) as xp
        from public.league_members m
       where m.week_start = prev_row.week_start
         and m.tier = prev_row.tier and m.group_no = prev_row.group_no
    )
    select count(*)::int,
           max(xp) filter (where user_id = p_user)
      into last_size, last_xp
      from grp;
    with grp as (
      select public.league_week_xp(m.user_id, prev_row.week_start) as xp
        from public.league_members m
       where m.week_start = prev_row.week_start
         and m.tier = prev_row.tier and m.group_no = prev_row.group_no
    )
    select 1 + count(*) filter (where xp > last_xp) into last_rank from grp;

    new_tier := prev_row.tier;
    if last_xp > 0
       and last_rank <= least(5, greatest(1, ceil(last_size / 3.0)::int)) then
      new_tier := least(prev_row.tier + 1, 4);
    elsif last_xp = 0 or (last_size >= 10 and last_rank > last_size - 5) then
      new_tier := greatest(prev_row.tier - 1, 0);
    end if;
  else
    -- New, or away for a while: one league down from the last one.
    select tier into older from public.league_members
     where user_id = p_user and week_start < w
     order by week_start desc limit 1;
    new_tier := greatest(coalesce(older, 1) - 1, 0);
  end if;

  -- One join at a time per league, so groups never pass 20.
  perform pg_advisory_xact_lock(hashtext('league:' || w || ':' || new_tier));
  select group_no into g from public.league_members
   where week_start = w and tier = new_tier
   group by group_no having count(*) < 20
   order by group_no limit 1;
  if g is null then
    select coalesce(max(group_no), 0) + 1 into g from public.league_members
     where week_start = w and tier = new_tier;
  end if;

  insert into public.league_members (user_id, week_start, tier, group_no)
  values (p_user, w, new_tier, g)
  on conflict (user_id, week_start) do nothing;

  select * into mine from public.league_members
   where user_id = p_user and week_start = w;
  return mine;
end;
$$;

-- Earning XP puts you in this week's league.
create or replace function public.league_join_on_xp()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  begin
    perform public.league_join(new.user_id);
  exception when others then
    null; -- never stop XP from being saved because of the league
  end;
  return new;
end;
$$;

drop trigger if exists league_join_on_xp on public.xp_events;
create trigger league_join_on_xp
  after insert on public.xp_events
  for each row execute function public.league_join_on_xp();

-- "Neha Dagar" → "Neha D."
create or replace function public.league_display_name(p_name text)
returns text
language sql
immutable
set search_path = ''
as $$
  select initcap(split_part(btrim(p_name), ' ', 1))
         || case when split_part(btrim(p_name), ' ', 2) <> ''
                 then ' ' || upper(left(split_part(btrim(p_name), ' ', 2), 1)) || '.'
                 else '' end
$$;

-- Your league group this week, best first. last_tier = your league last
-- week (null if you weren't in one), so the app can say "You moved up!".
create or replace function public.get_my_league()
returns table (
  tier int, last_tier int, rank int, display_name text, student_class text,
  xp int, streak int, is_me boolean
)
language plpgsql
security definer
set search_path = ''
as $$
declare
  mine public.league_members;
  prev_tier smallint;
begin
  if auth.uid() is null then
    return;
  end if;
  mine := public.league_join(auth.uid());
  select m.tier into prev_tier from public.league_members m
   where m.user_id = auth.uid() and m.week_start = mine.week_start - 7;

  return query
  with scores as (
    select p.id, p.name, p.student_class,
           case when p.last_quiz_date >= public.jaknow_today() - 1
                then p.streak_days else 0 end as streak,
           public.league_week_xp(m.user_id, mine.week_start) as score
      from public.league_members m
      join public.profiles p on p.id = m.user_id
     where m.week_start = mine.week_start
       and m.tier = mine.tier and m.group_no = mine.group_no
  )
  select mine.tier::int, prev_tier::int,
         (rank() over (order by s.score desc))::int,
         public.league_display_name(s.name), s.student_class,
         s.score, s.streak, s.id = auth.uid()
    from scores s
   order by 3, s.name;
end;
$$;

-- This week's XP for players in YOUR class only (top 50 + you).
create or replace function public.get_class_leaderboard()
returns table (
  rank int, display_name text, student_class text,
  xp int, streak int, is_me boolean
)
language sql
stable
security definer
set search_path = ''
as $$
  with me as (
    select p.student_class from public.profiles p where p.id = auth.uid()
  ),
  scores as (
    select p.id, p.name, p.student_class,
           case when p.last_quiz_date >= public.jaknow_today() - 1
                then p.streak_days else 0 end as streak,
           public.league_week_xp(
             p.id, public.league_week_of(public.jaknow_today())) as score
      from public.profiles p, me
     where me.student_class <> '' and p.student_class = me.student_class
  ),
  ranked as (
    select s.*, rank() over (order by s.score desc)::int as r
      from scores s
     where s.score > 0 or s.id = auth.uid()
  )
  select r, public.league_display_name(name), student_class, score, streak,
         id = auth.uid()
    from ranked
   where r <= 50 or id = auth.uid()
   order by r, name
$$;

revoke execute on function public.league_week_of(date) from public, anon;
revoke execute on function public.league_week_xp(uuid, date) from public, anon, authenticated;
revoke execute on function public.league_join(uuid) from public, anon, authenticated;
revoke execute on function public.league_join_on_xp() from public, anon, authenticated;
revoke execute on function public.league_display_name(text) from public, anon;
revoke execute on function public.get_my_league() from public, anon;
revoke execute on function public.get_class_leaderboard() from public, anon;
grant execute on function public.get_my_league() to authenticated;
grant execute on function public.get_class_leaderboard() to authenticated;
