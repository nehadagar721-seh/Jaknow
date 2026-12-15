-- PICTURE QUIZ FROM THE SERVER: new pictures reach the app without a new
-- APK. The app reads these tables (read-only) and falls back to the
-- pictures built into it (lib/data/picture_quiz.dart) when offline.
--
-- picture_sets       one card on the Pictures screen ("In the news", ...)
-- picture_questions  one picture + question in English and Hindi. The
--                    RIGHT answer is the FIRST option (the app shuffles).
--   image_path  file in the public Storage bucket 'pictures'; NULL = the
--               app's built-in assets/pictures/<key>.jpg
--   added_on    new pictures (last 30 days) come up more often
--   retire_on   from this India date the picture is no longer shown
--   active      false = hidden at once (e.g. a mistake)
-- Only the server (service role / SQL) can add or change rows.

create table if not exists public.picture_sets (
  id text primary key,
  title text not null,
  title_hi text not null,
  emoji text not null default '🖼️',
  sort int not null default 0
);

create table if not exists public.picture_questions (
  key text primary key,
  set_id text not null references public.picture_sets (id),
  question text not null,
  options text[] not null check (cardinality(options) = 4),
  explanation text not null,
  question_hi text not null,
  options_hi text[] not null check (cardinality(options_hi) = 4),
  explanation_hi text not null,
  credit text not null default '',
  image_path text,
  added_on date not null default (now() at time zone 'Asia/Kolkata')::date,
  retire_on date,
  active boolean not null default true
);

alter table public.picture_sets enable row level security;
alter table public.picture_questions enable row level security;

drop policy if exists "Anyone can read picture sets" on public.picture_sets;
create policy "Anyone can read picture sets" on public.picture_sets
  for select to anon, authenticated using (true);

drop policy if exists "Anyone can read live pictures" on public.picture_questions;
create policy "Anyone can read live pictures" on public.picture_questions
  for select to anon, authenticated
  using (active and (retire_on is null
    or retire_on > (now() at time zone 'Asia/Kolkata')::date));

grant select on public.picture_sets, public.picture_questions to anon, authenticated;

-- The pictures themselves: a PUBLIC bucket (anyone can view, only the
-- server can upload). Max 2 MB, JPEG/PNG.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('pictures', 'pictures', true, 2097152, array['image/jpeg', 'image/png'])
on conflict (id) do update
  set public = true,
      file_size_limit = 2097152,
      allowed_mime_types = array['image/jpeg', 'image/png'];
