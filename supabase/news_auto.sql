-- JaKnow: publish the day's 10 news stories (5 world + 5 India) AUTOMATICALLY (no AI, no one
-- needs to approve). Safe to run more than once.
--
-- The collect-news job saves fresh headlines as drafts, then calls
-- auto_publish_news(), which:
--   1. leaves out stories that don't suit students (crime, violence,
--      gossip, live blogs, photo/video posts, opinion pieces);
--   2. takes 5 WORLD stories, then 5 INDIA stories (the best of National,
--      Economy, Science, Sports in turn, one each first);
--   3. prefers exam-useful stories (ISRO, courts, Parliament, RBI,
--      schemes, summits, awards, records, medals…);
--   4. tops up to 10 from the other group if one is short.
-- If 10 stories are already published for the day (e.g. picked by hand in
-- the app's "Approve news"), it does nothing. The news admin can still
-- take any story back in the app.
--
-- news_picks(day) only SHOWS what would be picked (nothing changes).
-- auto_publish_news(day) picks AND publishes.

create or replace function public.news_picks(p_date date default null)
returns table (id bigint, category text, headline text, score int)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  day date := coalesce(p_date, public.jaknow_today());
  -- 10 a day: 5 WORLD stories, then 5 INDIA stories (all other areas).
  per_group constant int := 5;
  wanted constant int := 10;
  already int;
  world_already int;
  india_already int;
  india_areas constant text[] := array['National', 'Economy', 'Science', 'Sports'];
  -- Not for a students' app.
  skip constant text :=
    '\m(murder\w*|rape\w*|gang-?rape\w*|molest\w*|sexual\w*|suicide\w*|'
    'killed|kills|killing\w*|shooting\w*|gunm[ae]n|stabb\w*|shot dead|lynch\w*|kidnap\w*|abduct\w*|assault\w*|'
    'dead body|bodies|corpse|drugs?|liquor|bigg boss|divorce\w*|affair|'
    'gossip|horoscope|obituary|live updates|live|watch|photos|video|'
    'opinion|editorial|letters|podcast|quiz|crossword)\M';
  -- Good for general knowledge and exams.
  useful constant text :=
    '\m(isro|nasa|supreme court|high court|parliament|lok sabha|rajya sabha|'
    'president|prime minister|chief justice|cabinet|rbi|gdp|inflation|budget|'
    'gst|scheme|yojana|mission|launch\w*|satellite|space|summit|united nations|'
    'g20|brics|quad|asean|treaty|agreement|pact|mou|award\w*|prize|record\w*|'
    'first|world cup|olympic\w*|medal\w*|champion\w*|title|election commission|'
    'policy|scientists?|discover\w*|research\w*|study|economy|exports?|trade|'
    'census|monsoon|cyclone|heritage|unesco|tiger|wildlife|climate|'
    'renewable|solar|railways?|metro|bill|law|amendment|governor|'
    'appointed|minister|india\w*)\M';
begin
  select count(*),
         count(*) filter (where n.category = 'World'),
         count(*) filter (where n.category <> 'World')
    into already, world_already, india_already
    from public.news_items n
   where n.news_date = day and n.status = 'published';
  if already >= wanted then
    return;
  end if;

  return query
  with candidates as (
    select n.id, n.category, n.headline, n.created_at,
           (n.category = 'World') as is_world,
           (select count(*)::int
              from regexp_matches(lower(n.headline || ' ' || n.summary),
                                  useful, 'g')) as score
      from public.news_items n
     where n.news_date = day
       and n.status = 'draft'
       and lower(n.headline) !~ skip
       and lower(n.summary) !~ skip
  ),
  ranked as (
    select c.*,
           -- Place within its area (for India: one of each area first).
           row_number() over (partition by c.category
                              order by c.score desc, c.created_at desc, c.id)
             as place
      from candidates c
  ),
  ordered as (
    select r.*,
           row_number() over (
             partition by r.is_world
             order by
               case when r.is_world then 0
                    when r.place = 1 then 0 else 1 end,
               case when not r.is_world and r.place = 1
                    then coalesce(array_position(india_areas, r.category), 99)
               end,
               r.score desc, r.created_at desc, r.id
           ) as in_group
      from ranked r
  ),
  -- Up to 5 of each group...
  main as (
    select o.id, o.category, o.headline, o.score, o.is_world, o.in_group
      from ordered o
     where o.in_group <= per_group
                         - case when o.is_world then world_already
                                else india_already end
  ),
  -- ...and if one group is short, the best of the rest fill up to 10.
  extra as (
    select o.id, o.category, o.headline, o.score, o.is_world, o.in_group
      from ordered o
     where o.id not in (select m.id from main m)
     order by o.score desc, o.in_group, o.id
     limit greatest(0, wanted - already - (select count(*) from main))
  )
  select x.id, x.category, x.headline, x.score
    from (select * from main union all select * from extra) x
   -- World first, then India (the app shows them in two sections).
   order by case when x.is_world then 0 else 1 end, x.in_group;
end;
$$;

-- Picks AND publishes, numbering the stories after any that are already
-- published (0 = top story). Returns how many were published.
create or replace function public.auto_publish_news(p_date date default null)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  day date := coalesce(p_date, public.jaknow_today());
  already int;
  done int := 0;
  pick record;
begin
  select count(*) into already
    from public.news_items
   where news_date = day and status = 'published';
  for pick in select * from public.news_picks(day) loop
    update public.news_items
       set status = 'published', sort = already + done
     where news_items.id = pick.id;
    done := done + 1;
  end loop;
  return done;
end;
$$;

-- Only the server job (service role) may run these.
revoke execute on function public.news_picks(date) from public, anon, authenticated;
revoke execute on function public.auto_publish_news(date) from public, anon, authenticated;
grant execute on function public.news_picks(date) to service_role;
grant execute on function public.auto_publish_news(date) to service_role;
