-- "Delete my account" (Play Store step 2). Run once in the SQL editor.
--
-- The app calls delete_my_account() for the person who is logged in.
-- It removes their login (auth.users); every table with their rows is
-- linked to it with ON DELETE CASCADE, so those rows go too: profiles,
-- lesson_progress, xp_events, news_saves, boojho_usage, league_members,
-- group_members, news_admins, mumbai_users. Groups they made keep going
-- for the other members (study_groups.owner_id becomes NULL); groups left
-- with nobody in them are deleted here. The profile photo is deleted by
-- the app itself first (storage files can't be deleted from SQL).

create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
  gid bigint;
begin
  if me is null then
    raise exception 'not logged in';
  end if;
  -- Leave every group; a group with nobody left is deleted.
  for gid in select m.group_id from public.group_members m where m.user_id = me
  loop
    delete from public.group_members m where m.group_id = gid and m.user_id = me;
    delete from public.study_groups g
     where g.id = gid
       and not exists (select 1 from public.group_members m where m.group_id = gid);
  end loop;
  -- The login itself; everything linked to it is removed with it.
  delete from auth.users u where u.id = me;
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
