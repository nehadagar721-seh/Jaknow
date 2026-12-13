-- Profile "about me": a short bio and a chosen avatar (built-in cartoon
-- avatar id such as 'lion'; '' = the round initial). Users can change only
-- these on their own row (row-level security "Update own profile").
alter table public.profiles
  add column if not exists bio text not null default ''
    check (char_length(bio) <= 150),
  add column if not exists avatar text not null default ''
    check (char_length(avatar) <= 40);

grant update (bio, avatar) on public.profiles to authenticated;
