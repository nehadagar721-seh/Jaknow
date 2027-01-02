# JaKnow — project notes

## What the app is
JaKnow is a daily general knowledge and current affairs app for Android and iOS, built with Flutter.
- Logo: the Hindi "जा" in indigo, followed by "Know".
- Daily streak.
- Quizzes that get harder over time.
- 5 current-affairs updates per day.
- Learn topics: History, Geography, Politics, Science, Economy, Sports.
- Boojho: the AI guide, a friendly human cartoon character who speaks to the user.

## How to work with me (the developer is new to Flutter)
- Explain what you're doing in simple words.
- Work in small steps. After each step, stop and wait for me to run the app.
- Never do big rewrites without asking first.

## Code layout
- One file per screen under `lib/screens/` (e.g. `lib/screens/home_screen.dart`).
- Shared colours and text styles live in `lib/theme/`:
  - `app_colors.dart`: colour constants
  - `app_text_styles.dart`: text styles (fonts)
  - `app_theme.dart`: the app-wide `ThemeData`
- Always use these instead of hard-coding colours or fonts in screens.
- Pieces reused on several screens live in `lib/widgets/`:
  - `jaknow_logo.dart`: the "जाKnow" logo
  - `boojho.dart`: Boojho is the user's own Masko mascot picture
    (`assets/boojho/boojho_full.png` full body, `boojho_face.png` for the
    round `BoojhoAvatar`; made from the PNG of Masko mascot
    `fa005984-0af5-4a2a-8160-9bfa6076b055`). `BoojhoBackdropPainter` draws
    the amber circle, sparkles and shadow; the picture bobs, and wiggles
    while speaking, from one repeating AnimationController that the
    screen owns and passes in. `BoojhoFacePainter` paints over the picture
    (positions measured in `boojho_face.png` pixels; skin #F9B665): a quick
    blink once per loop (`boojhoBlinks`) and, while speaking, a smiling
    D-shaped mouth that opens with `boojhoTalk` (= the voice's
    `mouthOpenness`). Masko animations (with the `masko_player`
    Flutter package) can replace the still picture later.
  - `coming_soon.dart`: "coming soon" message for buttons with no screen yet
  - `back_circle_button.dart`: round outlined back button
  - `boojho_says.dart`: Boojho's round face with a speech bubble
  - `streak_pill.dart`: the white "🔥 7" streak pill
  - `app_bottom_bar.dart`: the Home / Quiz / News / Learn / Boojho bar
    (Boojho's tab shows his round face, `Boojho.faceImage`)
  - `step_indicator.dart`: "Step 1 of 2" with little bars
  - `confetti_burst.dart`: CELEBRATIONS. `ConfettiBurst(trigger: n)` plays
    one confetti burst each time `trigger` changes (no taps blocked, none
    with "reduce motion"); `HappyHop` makes Boojho hop; `ShakeOnce`
    shakes a wrong answer. Quiz: a right answer = confetti, a cheer
    (Shabash!, Brilliant!, …), "🔥 N in a row!" from 2 in a row, Boojho
    hops, phone buzz. Results: confetti if half or more right, a second
    shower for a perfect score.
- `setState(() { x = future; })`: always use braces when assigning a
  Future inside setState (an arrow `=>` returns the Future and crashes).
- Quiz questions live in `lib/data/quiz_questions.dart` (`QuizQuestion`;
  `quizForLevel(level)` gives 5 sample questions per level, now only a
  fallback). The DAILY QUIZ is `dailyQuiz()` in `lib/data/daily_quiz.dart`:
  questions from the Library's lesson quizzes (as many as the daily goal:
  5, 10 or 15; Home passes `count: _dailyGoal`), same all day, new each day
  (India date), Beginner → own class, Intermediate → class + GK, Exam
  ready → GK. Home's "Take today's quiz" uses it.
- Classes and levels live in `lib/data/study_levels.dart`: `studentClasses`,
  `suggestedLevel(class)` (Class 6–8 → Beginner, exams → Exam ready, else
  Intermediate), `levelNumber`, `quizLabel` (Basics/Foundation/Exam prep).
- LIBRARY. Lessons (`lib/data/lessons.dart`: `Lesson`, `LessonSection`)
  belong to courses (`lib/data/library.dart`: `Course`, `builtInCourses`).
  A course is either `CourseSection.forClass` (+ `studentClass`, Class 5–12)
  or `CourseSection.explore` (+ `collection`: `generalKnowledge` /
  `bharatKoJano`). Each lesson: unique `id`, 5+ key points ("Crisp"),
  optional `sections` ("Full read"), a "Remember" fact, a quiz (4 options).
  The SAME content is in Supabase (`courses` + `lessons` tables,
  `supabase/library.sql`); after changing content run
  `dart run tool/content_to_sql.dart` → `supabase/content.sql`, then apply
  it (lesson ids + question counts must match for scoring). Big batches
  can be applied without pasting: push, then in SQL `net.http_get` the
  raw GitHub URL of `supabase/content.sql` at that commit, check an md5 of
  the wanted lines against the local file, and `execute` only those lines.
  `LibraryService` loads from Supabase, falling back to `builtInCourses`.
  GK WORLD SPORTS: `gk-world-sports` (World Sports, Explore → General
  Knowledge, 10 lessons in 5 units, ids `gk-wsports-N`, `gk_world_sports.dart`,
  subject Sports): Olympics, hosts and legends, FIFA World Cup, world
  cricket, tennis and racquet sports, athletics/chess/F1/golf, trophies,
  sports words and team sizes, famous grounds, world bodies/awards/days.
  Big content batches live in `lib/data/content/` (one file per course,
  e.g. `gk_polity.dart` → `polityLessons`, ids `gk-polity-1`…`10`).
  FULL READ MUST BE A LONG READ: about one page, 450+ words per lesson
  (5–6 sections of ~80–100 words), never just 2–3 short paragraphs.
  All courses now follow this, and tests check it (Class 6–10 and all GK
  courses 450+ words; Class 5 is about half a page, 250+ words, for young
  readers). No repeated section headings within a lesson. Class 9 follows the new 2026-27
  NCERT book (Understanding Society, Part 1) but is split by subject
  (History, Geography, Civics, Economics); its lesson ids stay
  `class9-sst-N`. Class 11 keeps its current books for 2026-27 (new NCERT
  books are due in 2027-28): History, Political Science, Geography,
  Economics. Done so far: `class11-history` (World History, 7 lessons,
  `class11_history.dart`), `class11-constitution` (Constitution at Work,
  10 lessons, ids `class11-polsci-N`), `class11-physical-geography`
  (Physical Geography, 9 lessons, ids `class11-geo-N`),
  `class11-india-geography` (India: Physical Environment, 6 lessons, ids
  `class11-indgeo-N`), `class11-economic-development` (Indian Economic
  Development, 8 lessons, ids `class11-eco-N`), `class11-political-theory`
  (Political Theory, 8 lessons, ids `class11-poltheory-N`). Class 11 is
  complete. Statistics for Economics is skipped on purpose (the user's choice: it is
  sums and charts, which doesn't suit reading + quiz lessons). Class 12
  (current books; new Political Science books are due in 2027): done so
  far `class12-history` (Indian History: Sources and Stories, 12 lessons,
  ids `class12-history-N`), `class12-world-politics` (Contemporary World
  Politics, 7 lessons, ids `class12-worldpol-N`), `class12-politics-india`
  (Politics in India since Independence, 8 lessons, ids
  `class12-indpol-N`), `class12-human-geography` (Fundamentals of Human
  Geography, 8 lessons, ids `class12-humgeo-N`), `class12-india-people-economy`
  (India: People and Economy, 9 lessons, ids `class12-ipe-N`),
  `class12-macroeconomics` (Introductory Macroeconomics, 8 lessons, ids
  `class12-macro-N`, ideas not long sums). Microeconomics not done yet (it is
  graph- and sum-heavy; ask the user before adding it). Every school class now has courses. College / Preparing for exams /
  Not a student get a HAND-PICKED set of existing courses as "For you"
  (`learnerCourseIds` + `coursesForLearner()` in `library.dart`, also used by
  the daily quiz; exams → GK + BKJ Constitution/Science/World/Environment/
  Defence, college → Class 12 politics/economy + GK, not a student → Bharat
  Ko Jano + GK). Picked courses aren't repeated under Explore more.
  EVERY LESSON QUIZ HAS 7 QUESTIONS (raised from 3; the user's choice:
  3 felt too few). All courses are done; new lessons need 7 too. New questions are
  added with the scratchpad `addq.py` helper; finished courses go in
  `sevenQuestionCourses` in `test/library_test.dart`. In Supabase only the
  `questions` + `quiz` columns change (`quizsql.py` makes the updates).
  BHARAT KO JANO (Explore more → Bharat Ko Jano): done so far
  `bkj-culture-heritage` (Culture and Heritage, 10 lessons in 5 units,
  ids `bkj-culture-N`, `bkj_culture.dart`): dance, music, painting,
  crafts, temples, monuments, World Heritage, caves, festivals, fairs and
  living traditions; `bkj-great-indians` (Great Indians, 10 lessons, ids
  `bkj-greats-N`, `bkj_great_indians.dart`): thinkers, Bhakti and Sufi
  saints, reformers, women pioneers, freedom fighters, unsung heroes,
  scientists, nation-builders, writers, sports legends;
  `bkj-states-symbols` (Our States and Symbols, 10 lessons, ids
  `bkj-states-N`, `bkj_states_symbols.dart`): national symbols, days and
  honours, states and capitals by region, languages, city nicknames, holy
  places, natural wonders; `bkj-knowledge-science` (India's Knowledge
  and Science, 10 lessons, ids `bkj-science-N`, `bkj_knowledge_science.dart`):
  ancient maths and astronomy, Ayurveda, old engineering, ISRO, space
  missions, defence, atomic energy, Digital India, science institutions.
  `bkj-india-world` (India and the World, 10 lessons, ids `bkj-world-N`,
  `bkj_india_world.dart`): neighbours, agreements, non-alignment, foreign
  policy today, the UN, world groups, India's gifts, the diaspora,
  climate action, soft power; `bkj-sports-india` (Sports of India, 10
  lessons, ids `bkj-sports-N`, `bkj_sports_india.dart`): traditional
  games, wrestling and chess, cricket, hockey, football, the Olympics,
  other Olympic sports, Paralympics, sports bodies and awards;
  `bkj-economy-agriculture` (Indian Economy and Agriculture, 10 lessons,
  ids `bkj-econ-N`, `bkj_economy_agriculture.dart`): farming, crops,
  farming revolutions, food security, industries, MSMEs and start-ups,
  transport, trade, money and banking, work and growth; `bkj-democracy`
  (Constitution and Democracy in Action, 10 lessons, ids `bkj-demo-N`,
  `bkj_democracy.dart`): elections, Parliament at work, Articles,
  amendments, courts, landmark cases, watchdog bodies, citizens' laws,
  state governments, duties (the basics stay in GK Indian Polity);
  `bkj-environment` (Environment and Wildlife of India, 10 lessons, ids
  `bkj-env-N`, `bkj_environment.dart`): forests, wildlife, national parks,
  Project Tiger and cheetahs, biosphere reserves and wetlands, green heroes,
  laws, clean air/water/plastic, green energy, nature days and awards;
  `bkj-languages-literature` (Languages, Literature and Media, 10 lessons,
  ids `bkj-lit-N`, `bkj_languages_literature.dart`): languages, scripts,
  Vedas and epics, classical Sanskrit/Tamil, Bhakti-age writing, modern
  writers, famous books, literary awards, newspapers/radio/TV, cinema;
  `bkj-defence-security` (Defence and Security of India, 10 lessons, ids
  `bkj-def-N`, `bkj_defence_security.dart`): Army, Navy and Coast Guard,
  Air Force, wars since 1947, gallantry awards, women in the forces,
  border/armed police forces, police and intelligence, disaster response,
  joining up and defence days. Eleven Bharat Ko Jano courses so far. Each has 10 lessons in 5 units of 2
  (a test checks it). In the older courses the right answer is almost
  always option A in the DATA; the app MIXES the answers when showing them
  (the user's choice, Dec 2026): QuizScreen shuffles every question's
  answers each time it opens (`_questions`, `shuffleAnswers` from
  daily_quiz.dart), and so do chat "Quiz me" and the sample news quiz
  (speed round, challenge and pictures already did). Test:
  `test/answer_mix_test.dart`. New courses spread it over A–D anyway. The Explore
  list is long now: widget tests scroll to a course with `scrollTo`.
  Content is written in our own words: never copy textbook text (NCERT,
  Lucent, Bharat Ko Jano are copyrighted); cover their topics instead.
- Library screens: `library_screen.dart` ("For Class N" / "Explore more" /
  search; Home's Learn tab, Learn topics card and topic chips open it),
  `course_screen.dart` (lessons with ticks, "Continue" at the next
  unfinished one). Lessons have a Crisp / Full read switch
  (`preferFullRead`). `Ink` must sit on a `Material`, not inside a coloured
  `Container`, or it's painted underneath and invisible.
- News stories live in `lib/data/news_stories.dart` (`NewsStory`,
  `sampleStories`). These are REAL past events (2023–24) used as samples,
  not today's news. Never invent news: real daily stories need a server.
  REAL DAILY NEWS (done; the user's choices: PIB + newspaper RSS,
  headlines only with NO AI, and the user approves before anything goes
  live). Table `news_items` (`supabase/news.sql`): headline, short feed
  summary (never the whole article: copyrighted), source, url, news_date
  (India), status 'draft' → 'published' (the app can only read published
  rows). `Backend.fetchNews()` gives the last 7 days of published stories
  (India dates, `indiaToday()` from `daily_quiz.dart`). News tabs: Today
  (today's, up to 10; if none yet, the newest day's with an "aren't ready
  yet" note), Yesterday, This week (grouped by day), Saved (🔖 in the
  story sheet, logged-in users and real stories only; table `news_saves`,
  `supabase/news_saves.sql`, RLS: own rows, published stories only;
  `Backend.savedNews()` / `setNewsSaved(id, on)`; `NewsStory.id` = row id).
  News falls back to `sampleStories` with a "Sample stories" note. Real
  stories have no simpleWords/quiz, so those parts are hidden. "Read full
  story on <source>" opens `url` in the browser (`url_launcher`, https/http
  only). Edge Function `collect-news` (`supabase/functions/collect-news/`,
  verify_jwt off; it checks an `x-job-key` header against a Vault secret
  via `news_job_key_ok`, `supabase/news_job.sql`) saves fresh RSS items
  (The Hindu, Indian Express; PIB blocks Supabase with 403) as drafts.
  pg_cron job `collect-news-daily` runs it at 6:37 am IST every day.
  NEWS IS NOW AUTOMATIC (the user's choice: approving by hand every day
  isn't possible): after saving drafts, collect-news calls
  `auto_publish_news(day)` (`supabase/news_auto.sql`, service role only),
  which publishes 10 stories via `news_picks(day)`: WORLD + INDIA (the
  user's choice): 5 'World' stories (feeds: The Hindu international +
  Indian Express world), then 5 India stories (best of National, Economy,
  Science, Sports, one each first; scored by exam-useful words); skips
  crime/violence/gossip/live/photo/video/opinion headlines; if one group is
  short the other tops up to 10; does nothing if 10 are already published.
  News's Today tab shows "🌍 WORLD NEWS" (keys news-world) then "🇮🇳 INDIA
  NEWS" (news-india), up to 5 each (`NewsScreen.perSection`,
  `isWorldNews` = category 'World'); other tabs list world first per day.
  Approve news aims for 10 a day (`NewsApproveScreen.perDay`). `?dry=1` shows the picks.
  "Approve news" still lets the admin take a story back.
  How to run/approve: `supabase/NEWS.md`. APPROVING IN THE APP:
  `news_approve_screen.dart` (Profile → "Approve news", shown only to
  news admins). Admins are rows in `news_admins` (only the user's own
  mobile account; `supabase/news_admin.sql`); the server functions
  `is_news_admin`, `admin_news_list`, `admin_set_news` check it. First
  story picked = top (sort 0); taking one back renumbers the rest.
- App-wide helpers live in `lib/services/`:
  - `backend.dart`: accounts and saved profiles. Screens only use
    `Backend.instance` (never Supabase directly). `SupabaseBackend` is used
    when the app runs with `--dart-define-from-file=env.json`
    (SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY); otherwise `MemoryBackend`
    ("test mode", also used by tests). Login is mobile + 6-digit password,
    stored in Supabase Auth as `<mobile>@phone.jaknow.app` (no SMS costs);
    "Confirm email" must be OFF (otherwise Supabase rejects the hidden
    address as invalid). "Continue with Google" (Sign up + Log in) uses
    `signInWithOAuth`; the app comes back via
    `com.example.jaknow://login-callback` (AndroidManifest, Info.plist) or
    the same web page (run Chrome with `--web-port 3000`); setup steps in
    `supabase/GOOGLE_SIGNIN.md`. A failed Google login (e.g. "invalid
    client secret" in Supabase's Google provider: fix it in the dashboard)
    sets `Backend.googleSignInFailed` (web: error in the address,
    `urlHasSignInError`; phone: onAuthStateChange error right after
    "Continue with Google"), and main.dart shows "Google sign-in didn't
    work…" via `appMessenger`. After any login, `openAfterLogin` sends
    users without a class to the class step, others to Home.
    Supabase project: `khyrwtbjwkwnshrlebht` (Mumbai); the Supabase
    connector can run SQL/migrations but not change Auth settings. Database: `supabase/schema.sql` (profiles
    table, row-level security, auto-created on sign-up); setup steps in
    `supabase/SETUP.md`. `env.json` is git-ignored; never commit keys, and
    never put the Supabase secret/service_role key in the app.
  - `boojho_voice.dart`: Boojho's voice (`flutter_tts` text-to-speech).
    `BoojhoVoice.instance.say(text)`; main.dart calls `warmUp()` at start
    (voice set up once, `_setup`, while the opening plays) so he talks
    as soon as a screen appears; screens listen to `isSpeaking` so his
    mouth only moves while he talks. Stop the voice when leaving a screen.
    It picks the clearest English voice on the device (`voiceScore`,
    small preference for a MALE voice: the user does not want a female
    voice) and says "JaKnow" as "Jaa Know" (`forSpeech`). TWO WAYS TO
    SPEAK (the user's choice, he talked too much): `say(text)` = Boojho
    talks BY HIMSELF (screen opens, after answers); `sayNow(text)` = the
    user TAPPED 🔊 / his face / Listen (always speaks, un-mutes). Setting
    `talksByHimself` (Profile → Study settings → "Boojho talks by
    himself", key boojho-talks-switch, saved on the phone as
    'boojho_talks_by_himself', loaded by `warmUp`): off = `say` is silent.
    New tap-to-hear buttons must use `sayNow`. VOICE PICKER (the user's choice,
    free, no package): Profile → Study settings → "Boojho's voice"
    (key boojho-voice-row) opens `BoojhoVoicePicker`: "Automatic" + the
    phone's voices for the language, best first (`voicesForLanguage`, max
    30; Android "-network" voices +20 in `voiceScore`). Tap = pick + hear a
    sample (`chooseVoice`, `preview`). Saved per language on the phone
    ('boojho_voice_en' / '_hi'; `chosenVoice`); `_pickClearestVoice` uses it
    if the phone still has it. Tests use `BoojhoVoice.testVoices`. ASK BY VOICE (the user's
    choice; package `speech_to_text` PINNED to 7.4.0, the phone's own free
    recognition; 7.5+ rely on AGP's built-in Kotlin, but our
    gradle.properties has android.builtInKotlin=false, so they break the
    Android build. Any new plugin must `apply plugin: 'kotlin-android'`
    itself, check its android/build.gradle before adding it):
    `boojho_ears.dart` `BoojhoEars.instance` (tests swap in a fake):
    `listen(language, onWords, onEnd)` (en_IN / hi_IN, 20 s max, stops
    after 3 quiet s), `stop`, `cancel`, `isListening`. Chat's 🎤 (key
    chat-mic, red while listening) fills the box as words are heard and
    sends when the user stops; a SPOKEN question makes Boojho read his
    answers aloud with `sayNow` (`_voiceChat`), even when he doesn't talk
    by himself. Needs RECORD_AUDIO + the RecognitionService query
    (AndroidManifest) and the microphone/speech texts in Info.plist. Pitch 1.25 and
    normal speed, to sound like a young boy (closer to a voice sample the
    user sent; real voice cloning would need a paid online service).
    Lip sync: `mouthOpenness(t)` opens the mouth once per syllable of each
    word the device reports (`setProgressHandler`), closes between words,
    else follows `talkingRhythm` (about 4 syllables a second, with pauses). It speaks one sentence at a
    time with short pauses (`sentences`), to sound more natural.
  - ELEVENLABS VOICE for Boojho (agreed with the user; the phone voices
    don't suit the app). Key: network secret on api.elevenlabs.io, header
    xi-api-key (never ask for it in chat). The key has Text to Speech only
    (no user_read / voices_read / voice_generation), so the plan's remaining
    characters can't be checked from here: keep batches small. ElevenLabs
    BLOCKS voice descriptions of children ("boy", ages): the user designed
    "cartoon character" voices on the website and sent the ids.
    STEP 1 DONE. CHOSEN VOICE (the user's choice): id UQOBBQqsRQ5yluc18Lyi.
    English: model eleven_multilingual_v2, stability 0.55, similarity 0.75,
    style 0.15, speaker boost; write "JaKnow" as "Jaano" (others sounded
    wrong). Hindi: model eleven_v3, language_code "hi", stability 0.5,
    similarity 0.75, style 0 (multilingual_v2 stressed the Hindi words too
    much); "JaKnow" = "जा-नो". STEP 2:
    FIXED lines made ONCE with `tool/make_voice_lines.py <name> <en|hi>
    "<text>"` (has the voice id + settings) → `assets/voice/<en|hi>/<name>.mp3`,
    then listed in `BoojhoVoice.recordedLines` (name → EXACT English text the
    screen says; Hindi = its `hindiWords` entry). `_speak` checks
    `recordingFor(text, language)` first and plays the file with `just_audio`
    0.10.6 (its Android part is Java; its `audio_session` applies
    kotlin-android itself; mouth uses `talkingRhythm`), else phone TTS. So
    screens need no change; say/sayNow/mute/talksByHimself work the same.
    Done: 'intro' (Welcome; logged-in users never see it),
    'read_first' (a lesson opens), 'ready_go' (Speed round),
    'paheli_time' + 'everyday_pahelis' (Paheli screen), 'full_marks' (Quiz
    mix). SHORT REACTIONS (the user's choice instead of a paid plan for
    all content): 17 one-sentence lines inside changing text ('correct',
    'not_quite', quiz results' 'perfect_score' / 'well_done' /
    'good_effort' / 'every_mistake' / 'lesson_complete' / 'try_another_set'
    / 'ready_next_lesson' / 'come_back_tomorrow', games' 'new_best' and
    'again_*', Home's 'start_streak', 'lesson_done', and Paheli's
    'boojh_liya' + 'almost'; 'boojh_liya' uses the HINDI recording in both
    languages, the user wanted that word in his voice). `_speak` checks each
    SENTENCE (`sentences`) for a recording, so "Correct!" plays in his voice
    and the explanation after it in the phone voice. A reaction that is only
    part of a tr() phrase gets its Hindi in `recordedHindi` ('not_quite' =
    थोड़ा चूक गए।). A test checks each line is still in its screen's code (new line:
    add it to that test's `screens` map too) and has the same number of
    sentences in English and Hindi. Lines with names/numbers stay
    on the phone voice. Recording ALL content (2,604 quiz questions +
    explanations ≈ 470,000 letters EN+HI, plus key points/facts) would need a
    paid plan + server storage: the user said no for now. Spoken text may differ from the screen
    text ("Read first."). SHORT English lines use the script's `en-short`
    setting (stability 0.8, style 0, speed 0.9; the user found the normal
    one unclear for "Read first"). Quiz cheers are only shown, not spoken (Boojho
    says "Correct!" + the explanation). STEP 2 DONE (all fixed lines; a failed
    recording only prints "Boojho could not play …" in the flutter run
    log and falls back to the phone voice). The user's PC works on main:
    new work must be merged (pull request) before they can test it.
    `test/boojho_recordings_test.dart` checks every line has both files. Step 3: changing text
    (AI answers, lessons, news) stays on the phone voice: the free plan
    (~10 min a month) can't cover it live.
  - `reminders.dart`: phone notifications (`flutter_local_notifications`
    + `timezone`, all on the phone, no server). COME-BACK REMINDER (the
    user's choice): every app open (main) and every return to the app
    (`AppLifecycleListener` in main.dart) cancels and re-sets one
    notification for 6:30 pm two days later (`comeBackTime`), so it only
    shows after 2 days away. Text via tr() (Hindi in `hindi.dart`). Home
    asks to allow notifications once (`askPermissionOnce`). Small top-bar
    icon: the white star `res/drawable/ic_notification.xml`. Android needs
    desugaring + compileSdk 37 + the two receivers in the manifest. Tests
    never call `setUp`, so it does nothing there.
  - `boojho_brain.dart`: Boojho's hand-written GK facts and small talk.
  - BOOJHO AI (the user's choice: real AI, FREE tier; LESSONS FIRST, and
    since Dec 2026 also general questions + chat memory, the user's choice).
    The AI uses the matched lessons first; when they don't have the answer,
    or no lesson matched (lessonIds may be empty), it answers from general
    knowledge only when sure, kid-safe, no news (points to the News tab),
    and starts with a [GENERAL] tag that the function strips, replying
    `{answer, fromLesson: false}` → no "From the lesson" link.
    `askBoojho` returns `BoojhoAnswer?` = (text, fromLesson). A question with
    no new lesson match re-sends the LAST answer's lessons, and the last 10
    chat messages go as history, so follow-ups ("where was he born?") work.
    Without the AI everything falls back as below. `lesson_finder.dart` (`LessonFinder.find`) picks the 3
    best lessons for a question on the phone (English + Hindi; needs a
    title/key-point/Remember word and most of the question's words).
    `Backend.askBoojho(question, language, lessonIds, history)` calls Edge
    Function `ask-boojho` (verify_jwt off; reads the lessons with the
    service role, asks Google Gemini free tier with secret GEMINI_API_KEY,
    optional GEMINI_MODEL; OR, when secret GROQ_API_KEY is saved, Groq's free
    plan first (OpenAI-style API, GROQ_MODEL default openai/gpt-oss-120b),
    because the user's Google account gets new "AQ." keys that Google
    refuses with 401 ACCESS_TOKEN_TYPE_UNSUPPORTED; notes first, plain text, 2–5
    sentences, Hindi if the app is Hindi). Returns null when the AI is
    unavailable (no key, free limit used up): the chat then uses
    Boojho's own fact if one matches, else the lesson's sentences that best
    match the question (`LessonFinder.bestSentences`).
    Answers show "From the lesson: …" and "Read the lesson →". Explain
    simply / Tell me more ask the AI again (offline: Remember / more key
    points); Quiz me uses the lesson's quiz. No lesson match: old brain,
    then "I don't know". Tests: `MemoryBackend.boojhoAi`. Setup + keeping
    it free (never enable billing): `supabase/BOOJHO_AI.md`.
- LANGUAGES (the user's choice: ONLY English + Hindi, no other languages;
  buttons/menus/Boojho first, lessons stay English for now).
  `lib/l10n/language.dart`: `tr('English text', {'blank': value})` gives the
  chosen language (Hindi from `lib/l10n/hindi.dart` `hindiWords`, keyed by
  the exact English; missing = English). `Language.current` ('en'/'hi'),
  `Language.choose(code)` saves it (shared_preferences) and bumps
  `Language.changes`, which rebuilds the whole MaterialApp (main.dart keys it
  by that number; the opening plays only once per start). First start:
  splash → `language_screen.dart` ("Choose your language / अपनी भाषा चुनें":
  English, हिन्दी) → Welcome. Profile → STUDY SETTINGS →
  Language switches any time. Boojho speaks Hindi with a hi-IN voice
  (`BoojhoVoice.useLanguage`, `voiceScore(language:)`). All text styles fall
  back to Noto Sans Devanagari for Hindi letters. Translated so far: bottom
  bar, EVERY screen (Welcome, Home, Profile, Quiz, Results, Speed round,
  Library, Course, Lesson, News, chat, Sign up, Log in, Class, Level,
  Features, Leaderboard, Approve news), shared widgets and Boojho's fixed
  chat replies; lesson/quiz/news CONTENT stays English (a test checks every tr() phrase in those files
  has Hindi with the same {blanks}). Tests that start JaKnowApp with the
  splash set `Language.chosen = true` so it doesn't ask.
- HINDI LESSON CONTENT (the user asked to translate the content; done course
  by course). `lib/data/hindi/hi_<course>.dart` = the same lessons in Hindi
  (SAME ids, same number of sections/key points/questions, SAME right answers,
  English `topic` key kept), registered in `lib/data/hindi/hindi_content.dart`
  (`hindiLessons`, `hindiCourseText` id → (title, description)).
  `coursesInLanguage()` swaps them in when the app is Hindi; LibraryService.
  courses() returns that (and Home/Profile fallbacks use it), so lessons, lesson
  quiz, daily quiz, speed round, fun fact all follow. Untranslated courses stay
  English. Hindi lives only in the app (Supabase stays English; ids match).
  Workflow: `dart run tool/_export_course.dart <course-id> out.json` (exact
  English), translate into a Python list of dicts, generate the Dart file,
  check against the English. `test/hindi_content_test.dart` checks every
  Hindi lesson against its English one. DONE: gk-polity (भारतीय राजव्यवस्था), gk-indian-geography (भारत का भूगोल), gk-modern-india (आधुनिक भारत), gk-medieval-india (मध्यकालीन भारत), gk-indian-economy (भारतीय अर्थव्यवस्था), gk-world-geography (विश्व भूगोल), gk-world-sports (विश्व खेल). All 7 GK courses are done. Bharat Ko Jano: bkj-culture-heritage (संस्कृति और विरासत), bkj-great-indians (महान भारतीय), bkj-states-symbols (हमारे राज्य और प्रतीक), bkj-knowledge-science (भारत का ज्ञान और विज्ञान), bkj-india-world (भारत और विश्व), bkj-sports-india (भारत के खेल), bkj-economy-agriculture (भारतीय अर्थव्यवस्था और कृषि), bkj-democracy (संविधान और लोकतंत्र), bkj-environment (भारत का पर्यावरण और वन्यजीव), bkj-languages-literature (भाषाएँ, साहित्य और मीडिया), bkj-defence-security (भारत की रक्षा और सुरक्षा). All 11 Bharat Ko Jano courses are done. Classes: class5-evs (हमारा पर्यावरण), class6-history-ancient-india (प्राचीन भारत), class6-geography (पृथ्वी और हम), class6-civics (साथ मिलकर रहना). Class 6 is done. class7-history (राजा और राज्य), class7-geography (हमारा पर्यावरण), class7-civics (लोकतंत्र और हम). Class 7 is done. class8-history (व्यापार से आज़ादी तक), class8-geography (संसाधन और विकास), class8-civics (संविधान और हम). Class 8 is done. class9-history (प्रारंभिक भारत और विश्व), class9-geography (पृथ्वी और जलवायु), class9-civics (लोकतंत्र और चुनाव), class9-economics (अर्थशास्त्र: पहले क़दम). Class 9 is done. class10-history (आधुनिक दुनिया का निर्माण), class10-civics (लोकतंत्र कैसे काम करता है), class10-geography (भारत के संसाधन), class10-economics (विकास को समझना). Class 10 is done. class11-history (विश्व इतिहास), class11-constitution (संविधान: सिद्धांत और व्यवहार), class11-political-theory (राजनीतिक सिद्धांत), class11-physical-geography (भौतिक भूगोल), class11-india-geography (भारत: भौतिक पर्यावरण), class11-economic-development (भारतीय आर्थिक विकास). Class 11 is done. class12-history (भारतीय इतिहास: स्रोत और कहानियाँ), class12-world-politics (समकालीन विश्व राजनीति), class12-politics-india (स्वतंत्र भारत में राजनीति), class12-human-geography (मानव भूगोल के मूल सिद्धांत), class12-india-people-economy (भारत: लोग और अर्थव्यवस्था), class12-macroeconomics (समष्टि अर्थशास्त्र: एक परिचय). Class 12 is done. EVERY course in the Library is now in Hindi; new courses need a Hindi file too.
- APP ICON (the user's choice: open book + rising gold star + "जाKnow"
  name, on deep indigo #1A1D6E with a soft glow; premium, not Hindi-only).
  Source pictures in `assets/icon/` (`app_icon.png` 1024 full,
  `app_icon_foreground.png` + `app_icon_background.png` for Android
  adaptive icons, content at 60% so round masks don't cut it). Written
  straight into `android/app/src/main/res/mipmap-*` (`ic_launcher`, plus
  `mipmap-anydpi-v26/ic_launcher.xml`) and the iOS `AppIcon.appiconset`
  (no new package).
- OPENING (`splash_screen.dart`, no design): every app start first shows
  the big "जाKnow" logo (`JaKnowLogo(size: 64)`, NOT the app icon picture:
  the user's choice) popping in with a white shine sweeping across the
  letters, Boojho popping up and the TAGLINE "चलो जानें कुछ नया" / "Let’s learn
  something new." (`SplashScreen.tagline`; the user's choice, it replaced
  "जानो आज, जीतो कल") (3.6 s, tap to
  skip), then fades into Welcome / Class / Home. `JaKnowApp(showSplash:
  false)` skips it in tests.
- Screens so far: Welcome (`design/1-welcome.png`) → Features
  (`design/2-features.png`; its five cards can be TAPPED: `openHome(context,
  openTab: 'Quiz' / 'News' / 'Learn' / 'Boojho')` opens Home and that part
  straight away, streaks card = just Home; when NOT logged in a card opens
  Sign up first, so the account is saved). TEST MODE WARNING:
  `widgets/test_mode_note.dart` shows a red note on Sign up / Log in when
  the app was built without env.json (accounts are then not saved). → Sign up (`design/3-sign-up.png`) → Home
  (`design/4-home.png`). A valid sign-up opens Level, step 1 of 2
  (`design/5-level.png`); its Continue opens Home until step 2 exists.
  Home's "Take today's quiz" and Quiz tab open Quiz (`design/6-quiz.png`),
  which returns the score with `Navigator.pop(score)`. AUTO-NEXT (the user's
  choice): a RIGHT answer moves to the next question by itself after
  `QuizScreen.autoNextDelay` (1.3 s, confetti + cheer first); a WRONG answer
  waits for "Next question" so the explanation can be read. After the last
  question the quiz shows its results (`quiz_results_screen.dart`,
  `design/7-results.png`) inside the same screen; Continue returns to Home,
  which adds today to the streak. XP: 10 per right answer, 100 per level
  (new users start at 0 streak and 0 XP).
  Home's "Current affairs" card and News tab open News (`design/8-news.png`);
  it pops with 'Quiz' if its Quiz tab is tapped, and Home opens the quiz.
  The Library opens lessons (`design/9-lesson.png`). When a lesson opens,
  Boojho only says (and shows) "Read first" / "पहले पढ़ो" (the user's
  choice), not the lesson's long intro. Its quiz uses QuizScreen with `forLesson: true`
  (results say "Lesson complete!", no streak); then "Next lesson".
  Home's Boojho tab and "Ask Boojho anything" open the chat
  (`boojho_chat_screen.dart`, `design/10-boojho-chat.png`).
  NO SKIP BUTTONS (the user's choice, Dec 2026): Welcome's "Skip intro",
  Features' "Skip" and Sign up's "Skip" were removed, so everyone signs up
  or logs in (tests check they stay gone). Level's Continue opens Home via
  `openHome(context, name: ..., dailyGoal: ...)`, which clears the intro screens behind it.
- PICTURE QUIZ (the user's idea; audio questions and current-affairs
  pictures come later). Bottom bar has a 6th tab, Pictures
  (`picture_quiz_screen.dart`): sets of photo questions (monuments, world
  landmarks, famous Indians, flags), practice only (QuizScreen
  `practiceTitle`: score + accuracy, no XP/streak/leaderboard).
  `lib/data/picture_quiz.dart` (`PictureSet`, `PicturePuzzle`, English +
  Hindi, right answer first, shuffled each play) is MADE BY A SCRIPT from
  freely licensed Wikimedia Commons photos in `assets/pictures/<key>.jpg`
  (640 px); each question keeps its photo credit + licence, shown under the
  picture. `QuizQuestion.image` / `imageCredit` add a picture to any question.
  Other screens' tabs pop with the tab name; Home's `_onTab` opens it.
  DAILY QUIZ PICTURES: `dailyQuiz(pictures: picturesForGoal(goal))` swaps
  the last 1 (goal 5) or 2 (goal 10/15) questions for picture questions
  (same all day, never first, spread out); they count for XP like any
  question. The quiz's topic chip shrinks with "…" for long set names.
  "📰 IN THE NEWS" (first set): current-affairs photos of REAL events
  2022-2025 (Chenab Bridge, new Parliament, Bharat Mandapam/G20, Ram Mandir,
  Atal Setu, Pamban Bridge, Vande Bharat, Shubhanshu Shukla, Sunita Williams,
  Neeraj Chopra, Gukesh…); every question names the YEAR so it stays true.
  Never invent news.
  PICTURES FROM THE SERVER (the user's choice: new pictures arrive without a
  new APK, old ones come up less often). Tables `picture_sets` +
  `picture_questions` (`supabase/pictures.sql`, read-only for the app;
  right answer FIRST; `image_path` in the PUBLIC Storage bucket `pictures`,
  NULL = the app's built-in `assets/pictures/<key>.jpg`; `added_on`;
  `retire_on`; `active`). `Backend.fetchPictureSets()` → `picturesFromRows`;
  `PictureService` (`current` = last server answer or built-in `pictureSets`,
  `load()`): the Pictures tab reloads on open, Home loads in the background
  and the daily quiz uses `current`. `QuizPicture` widget shows asset or
  network pictures. `freshFirst` (in `picture_puzzle.dart`, with the
  classes; `picture_quiz.dart` is only the generated list): pictures added
  in the last 30 days are 3x as likely to come first, in sets and in the
  daily quiz. The built-in 93 are on the server too
  (`flutter test tool/pictures_to_sql.dart` → `supabase/pictures_content.sql`,
  added_on 2026-01-01). NEW pictures go ONLY to the server (row + file in the
  bucket); the app doesn't need them as assets. HOW TO ADD: find freely
  licensed Commons files (category pages work when search is flaky), then
  the Edge Function `add-pictures` (verify_jwt off, `x-job-key` = the news
  job key from Vault, called from SQL with net.http_post) copies each photo
  from upload.wikimedia.org (or this repo's raw GitHub files) into the
  bucket as `<key>.jpg`; first as `c_<key>_<i>` candidates to look at (this
  session can read the bucket's public URLs), then the chosen one under
  its key, and `{"remove": [...]}` deletes the rest. Question rows go in
  `supabase/pictures_server.sql` (a record of every server-only picture).
  SOUND QUESTIONS were tried with the `audioplayers`
  package and taken out again (the user's app stopped building on the
  phone); ask before adding a sound package again.
- SPEED ROUND (`speed_round_screen.dart`, Home's dark "⚡ Speed round" card
  under the quiz card): 3-2-1-Go, 60 s, every question from the student's
  lessons (`speedRoundQuestions` in `daily_quiz.dart`, new order each round,
  answers A–D shuffled by `shuffleAnswers`), tap = quick green/red then the
  next question, mini confetti, "🔥 N in a row", red timer in the last 10 s.
  Results: score, answered, accuracy, best in a row, "New best! 🎉".
  Its clock is an AnimationController with `AnimationBehavior.preserve`:
  without it Flutter runs it ~20x faster when the phone has animations off
  (battery saver / "Remove animations"), and the 60 s lasted ~3 s.
  Practice only: NO XP or streak. Best score saved on the phone with
  `shared_preferences` (`SpeedBest`; tests call
  `SharedPreferences.setMockInitialValues({})`).
- MORE FUN (the user's choice, done one step at a time, in this order):
  1 Who am I? (done), 2 new quiz types (done: Quiz mix), 3 This day in history (done), 4 map games (done), 5 lesson stories (done), 6 news →
  related lesson (done), 7 challenge a friend on WhatsApp (done), 8 weekly leagues +
  class/school leagues (8a weekly leagues + My class done; 8b done as
  GROUPS instead of school leagues, the user's choice so adults can play).
- 🎮 PLAY SECTION on Home (the user's choice, to make Home shorter): under
  the quiz card a "🎮 PLAY" heading (key `play-section`), the wide dark
  Speed round card, then a 2×2 grid of `_PlayTile`s (128 high: emoji
  circle, title, short subtitle or "Best: N"): Who am I? (indigo), Quiz mix
  (green) / Challenge a friend (WhatsApp green), Map game (amber). Tiles
  keep the old card keys (who-am-i-card, quiz-mix-card, challenge-card,
  map-game-card). The sections below describe each game's old card
  position; they now live in this grid.
- WHO AM I? (`who_am_i_screen.dart`, Home's indigo "🕵️ Who am I?" card
  under the speed round): `lib/data/who_am_i.dart` `whoAmIPuzzles` (24,
  English + Hindi, own words; 4 clues hardest first, answer + 3 wrong, a
  bonus fact). A round = 10 random puzzles (`whoAmIRoundSize`; the user's choice, was 5); points 40/30/20/10 by clues seen
  (`whoAmIPoints`), wrong = 0; Boojho says the answer + fact. Practice only
  (no XP); best score on the phone (`WhoAmIBest`).
- QUIZ MIX (`quiz_mix_screen.dart`, Home's green "🎲 Quiz mix" card under
  Who am I?): `lib/data/quiz_mix.dart` (English + Hindi, own words):
  `trueFalseQuestions` (32; explanation starts True/False, सही/ग़लत),
  `timelineSets` (12 × 4 events, OLDEST FIRST in the list; tap oldest →
  newest, tap a number again to take it back), `matchSets` (12 × 4 pairs;
  tap left then right). A round (`quizMixRound`, 10 challenges, the user's
  choice, was 6): 6 TF, 2 different timelines, 2 different match sets =
  140 points (TF 10; timeline 5 per right place; match 20 − 5 per
  wrong try). Practice only; best on the phone (`QuizMixBest`). Home is
  long now: tests `ensureVisible` cards before tapping.
- ON THIS DAY (`on_this_day_screen.dart`, Home's white "📅 ON THIS DAY ·
  17 December" card under the fun fact): `lib/data/on_this_day.dart`
  `historyEvents` (~70 REAL events, one per date, English + Hindi, own
  words; the text never contains the year, because the year is the
  question). `historyFor(indiaToday())` = today's event, else the next one
  coming up ("📅 COMING UP"). Guess the year from 4 (`yearChoices`, never in
  the future), Boojho says the year + "N years ago", then "MORE IN <month>".
  Only add dates you are sure of. No XP.
- MAP GAME (`map_game_screen.dart`, Home's amber "🗺️ Map game" card under
  Quiz mix): `lib/data/india_map.dart` is GENERATED (don't edit) from the
  DataMeet India community state map (github.com/datameet/maps,
  States/Admin2, CC BY 4.0, follows INDIA'S OFFICIAL BOUNDARY: all of J&K,
  Ladakh with Gilgit-Baltistan and Aksai Chin), borders simplified with
  shapely (tolerance 0.035°), 36 states/UTs, labels from the simplified
  shapes. Credit `MapGameScreen.credit` is shown under the map (licence).
  Never use a map with another boundary. `widgets/india_map.dart`:
  `IndiaMap` (CustomPaint, colours + names per state, tap → state key),
  `stateAt` (smallest area first, so tiny states beat big neighbours; a
  tap within 12 map units of a border counts). `lib/data/map_quiz.dart`
  `mapPlaces` (28 states + J&K + Ladakh; capital / famous place / culture,
  English + Hindi; no capital question for shared Chandigarh). Round = 10
  states (`mapRoundSize`, was 8), 10 points each; pinch to zoom (InteractiveViewer). Practice only;
  best on the phone (`MapGameBest`).
- STORIES. Home's "📖 STORIES · YOU WERE THERE" row (round circles under
  "Ready to sharpen your mind?") opens CHAT STORIES (the user's choice from
  a sample of chat / comic / you decide, `design/story-styles-sample.png`):
  `chat_story_screen.dart` + `lib/data/chat_stories.dart` `chatStories`
  (10, English + Hindi with the SAME lines in the same order, own words; a
  made-up person, real events: Ram Singh 1857, Sindhu Mohenjo-daro,
  Ashoka's scribe, Vijayanagara horse trader, Salt March, Constitution
  reporter, midnight 1947, Chandrayaan-3, monsoon farmer, Neeraj Chopra).
  Lines: `ChatLine.day` (date chip), `.them` (message after "typing…",
  `ChatStoryScreen.typingTime`), `.choice` (2 `ChatOption`s: your tap is
  sent as your bubble, they answer THAT reply), `.fact` (Boojho's "Real
  fact" card with a speaker). End: "Read the lesson →" pops 'lesson' and
  Home opens `lessonId`. Watched ids (`SeenStories` in `story_screen.dart`,
  on the phone) get a grey ring and move to the end.
  STORY BATCHES: `chatStoryBatches` = [batch 1
  (`chatStoriesBatch1`, the first 10), batch 2 (`chatStoriesBatch2` in
  `chat_stories_2.dart`: Shivaji's coronation, Nalanda, Quit India, first
  election, 1983 World Cup, Green Revolution, Mangalyaan, Kalpana Chawla,
  Taj Mahal, Chipko)]; `chatStories` = all. ONE NEW STORY PER STORY READ
  (the user's choice, Dec 2026; before, a batch waited until ALL earlier
  stories were read, and reading 3–4 showed nothing new):
  `unlockedStories(seen)` = the first batch + one more story (in order) for
  each story read to the end, so ~10 unread are always on show; the later
  batches' unread stories get an amber "NEW" tag (key `story-new-<id>`).
  With 20 stories, they run out after about 10 reads: write the next batch
  before then. New batches: 10
  stories each, a new file, added at the END of `chatStoryBatches`.
  Every lesson also has "📖 Watch as a story" (`story_screen.dart`
  tap-through slides, `storyFromLesson`: title, key points, Remember),
  whose last slide starts the lesson quiz.
- NEWS → LESSON (`lib/data/news_links.dart` `lessonsForNews`): each news
  story sheet shows "📚 LEARN THE BACKGROUND" with up to 2 lessons (tap =
  close the sheet, open `LessonScreen`). `newsTopics` = hand-picked news
  words (whole words/phrases: ISRO, G20, FTA, GST, IPL, tiger…) → lesson
  ids, best first; headline words before summary words; `notIn` skips a
  category (Sri Lanka in Sports ≠ neighbours); `headlineOnly` for common
  words (law, act, assembly). Then Boojho's `LessonFinder` on the HEADLINE
  only, if its score ≥ `newsFinderMinScore` (150; lower gave silly matches).
  No match = no section (better than a wrong lesson). Tuned on 40 real
  headlines (`test/news_links_test.dart`). Ids work in Hindi too.
- CHALLENGE A FRIEND (`challenge_screen.dart`, Home's WhatsApp-green
  "⚔️ Challenge a friend" card under the map game; NO server, NO login):
  `lib/data/challenge.dart`. `Challenge(seed, score, seconds)` ↔ a 9-letter
  CODE (`code` / `fromCode`, Crockford letters, last letter = check for
  typos; plain sums not bit shifts so it works on web). `challengeQuestions
  (seed)` = 10 questions (`challengeSize`, was 5; the code keeps the
  score in a 0–15 slot: `(seed * 16 + score) * 1024 + seconds`) from `challengeCourseIds` (GK + Bharat Ko Jano, the
  finished courses; NEVER reorder, add new ones at the END) with answers
  shuffled by the same Random, so a code gives the same questions (also in
  Hindi). Play (timer counts up, 0.9 s green/red then next) → code + "Send
  on WhatsApp" (`ChallengeScreen.openLink` of `https://wa.me/?text=…`,
  tests replace it) / "Copy the message". Friend: "I have a code" → same
  questions → `challengeWinner` (more right, then faster; tie) → "Tell
  your friend on WhatsApp". Practice only: no XP. `AppColors.whatsApp`.
- WEEKLY LEAGUES (step 8a, `supabase/leagues.sql`, applied): Bronze 🥉,
  Silver 🥈, Gold 🥇, Emerald 💚, Diamond 💎 (`leagueNames`/`leagueEmojis`
  in backend.dart, tier 0–4). Each India week (Mon–Sun) a player is in a
  group of up to 20 (`league_members`, RLS on, no policies, only functions
  touch it). Joining is lazy, NO cron: a trigger on `xp_events` or opening
  the league (`get_my_league`) calls `league_join`, which uses last week's
  result: top 5 (at most a third of the group, at least 1, with XP) move up,
  bottom 5 of a group of 10+ or 0 XP move down, away a while = one down;
  new players start in Bronze. `get_class_leaderboard` = this week's XP for
  your class only. App: `Backend.myLeague()` (`League`: tier, lastTier,
  rows) and `classLeaderboard()`; MemoryBackend = everyone in one Bronze
  group. Leaderboard screen tabs: League (default; banner with days left,
  "Top N move up to X", last week's move; ▲ MOVING UP / SAFE / ▼ MOVING
  DOWN zones), My class, This week, All time (keys `board-<name>`). Home's
  🏆 card shows "🥉 Bronze League · #N · X XP".
- GROUPS (step 8b, `supabase/groups.sql`, applied): anyone makes a group
  (class, school, family, coaching, office, friends) with a 6-letter join
  code (no 0/O/1/I/L/U); tables `study_groups` + `group_members` (RLS on,
  no policies). Functions `my_groups`, `create_group` (2–40 letters; max 10
  groups each, 5 made a day), `join_group` (case/spaces/dashes ignored, max
  200 members), `leave_group` (last one out deletes it),
  `get_group_leaderboard` (members only, this week's XP). Errors are keys
  `group:…` → `StudyGroup.errorMessages` (shown with tr()). App:
  `Backend.myGroups/createGroup/joinGroup/leaveGroup/groupLeaderboard`;
  `widgets/groups_panel.dart` (`GroupsPanel`, keys group-create, group-join,
  group-chip-<id>, group-code, group-invite, group-copy, group-leave):
  invite = WhatsApp via `ChallengeScreen.openLink`. Leaderboard tabs are now
  League · Groups · My class · Everyone (This week / All time switch inside;
  quiz results' "See full leaderboard" opens Everyone).
- PAHELI TIME (the user's idea; sample `design/paheli-time-sample.png`):
  after the FIRST daily quiz of each India day (Home's `_openQuiz`, after
  the score is saved; `PaheliDays.showToday()` on the phone), `paheli_screen.dart`
  pops up: blue intro "🧩 Paheli time!" (Let's go! / Not now), then 3 GK
  pahelis (`gkPahelisFor(day)`, answers are GK things from our lessons),
  then "🧩 7 more pahelis" about everyday things (`morePahelisFor(day)`:
  home, food, nature, body). `lib/data/pahelis.dart`: `gkPahelis` (30) and
  `everydayPahelis` (35), English + Hindi, our own words; the card always
  shows the rhyming Hindi riddle "बूझो तो जानें!" (+ English meaning when
  the app is English), 🔊 reads it, hint = 10 points instead of 20, 4
  shuffled options, Boojho says "Boojh liya! 🎉" + a real fact. Same
  pahelis all day, no repeats until the pool is used up. Paheli streak on
  the phone (`PaheliDays`, days in a row with the 3 done). Practice only:
  no XP. Not after lesson / picture quizzes. When it closes, Home scrolls
  back to the quiz card (`_scrollToQuizCard`; the user's choice). Boojho
  never reads emojis aloud (`BoojhoVoice.withoutEmojis`; "🎉" was "party
  popper"). ANY TIME (the user's choice):
  a slim indigo "🧩 More pahelis · Everyday riddles" strip under Home's 🏆
  Leaderboard card (`_PaheliStrip`, key paheli-strip) opens
  `PaheliScreen.anyTime()`: no intro, 7 random everyday pahelis
  (`randomEverydayPahelis`, none repeated on that screen until the pool runs
  out), then "🧩 7 more pahelis" again and again; no streak change.
- DAILY FUN FACT: `lib/data/fun_fact.dart` `funFactFor(courses)` picks one
  lesson's "Remember" fact per India day (fixed shuffled order, no repeats
  until all are shown). Home's amber "💡 DID YOU KNOW?" card (under the
  quiz card): speaker = Boojho says it, "Read the lesson →" opens it.
- Home uses a lighter background (`AppColors.creamLight`, #FFFBF2) and soft
  card borders (`AppColors.cardBorder`), as in its design.
- BROWSE TOPICS (the user's idea): Home shows 6 picture cards, 2 per row
  (`_TopicCard`, keys `topic-<name>`), not the design's small chips. The
  pictures are our own drawings (king + fort, mountains + river valley,
  Parliament + vote, rocket, ₹ + chart, cricketer/runner/footballer) saved
  as `assets/topics/<name>.png` (480x330). Tapping a card works as before:
  Boojho says the line and the Library opens on that topic.
- Sign-up password is exactly 6 digits (the user's choice, not the design's
  "at least 8 characters"). Sign up creates a real account, then opens
  Class (`class_screen.dart`, step 1 of 2, no design), then Level (step 2,
  suggested level pre-selected with a "For you" tag), whose Continue saves
  class + level + daily goal. "Log in" opens `log_in_screen.dart` (no
  design). A logged-in user starts on Home.
- Profile (`profile_screen.dart`, no design) opens from the round initial
  button next to Home's streak pill: details, streak/XP/level, study
  settings (class, level, goal — editable, saved), saved lessons, Log out.
  ABOUT ME (the user's choice: avatars first, a real photo later as a
  separate step): tap the round picture → pick one of 12 built-in avatars
  (`lib/data/avatars.dart`, emoji on a soft circle, never rename an id) or
  "Use my initial"; "+ Add a short bio" (150 letters). Saved in
  `profiles.bio` / `profiles.avatar` (`supabase/profile_about.sql`, users can
  update only these + class/level/goal/name) via `Backend.saveAboutMe`.
  `ProfileAvatar` widget; Home's round profile button shows the avatar too.
  REAL PHOTO (done): the picture panel also has "Choose from gallery" /
  "Take a photo" (`image_picker`, 512 px, quality 80, max 1 MB;
  `ProfileScreen.pickPhoto` is replaced in tests). The photo goes to the
  PRIVATE Storage bucket `avatars` at `<user id>/avatar` (only its owner
  can read/change it, `supabase/profile_photos.sql`); `profiles.avatar`
  becomes 'photo:<millis>' (`isPhotoAvatar`). `Backend.savePhoto(bytes)` /
  `photoBytes(avatar)` (cached Future). Others never see the photo.
- BADGES (`lib/data/badges.dart`, `badgesFor(profile, progress, courses)`):
  17 badges worked out from real progress, nothing stored: streaks 3/7/30/100
  (uses `Profile.bestStreak` = server column `profiles.best_streak`, kept by
  `record_daily_quiz`, `supabase/badges.sql`, so they stay after a missed
  day), XP 100/500/2000, lessons done 1/10/50/150, perfect lesson quizzes
  1/10/50, a finished course, a finished Bharat Ko Jano course, lessons in 5
  subjects. Profile shows "BADGES · N OF 17" (earned in colour first, the
  rest faded with a progress bar; tap = how to earn). Profile's lessons
  card now counts lessons done across ALL courses. Profile is a lazy list:
  tests use `scrollUntilVisible` to reach Log out / Approve news.
- Scoring is done by the SERVER (`supabase/progress_and_leaderboard.sql`):
  the app can't write xp/streak columns. Daily quiz → `recordQuiz(correct,
  total)` → `record_daily_quiz` (yesterday → streak +1, missed a day → 1;
  XP only for the first daily quiz each day, India date). Lesson quiz →
  `recordLessonQuiz` → `record_lesson_quiz` (best score saved; XP only for
  beating it; lesson IDs must exist in the `lessons` table, e.g.
  'ancient-india-2' = `Lesson.id`). Bookmarks → `setLessonBookmark`.
  `Profile.afterQuiz` mirrors the daily rules for test mode. Results show
  the real XP via `xpForScore`. Skipped sign-up = nothing saved.
- Leaderboard (`leaderboard_screen.dart`, no design): `get_leaderboard`
  ('week' = XP since Monday from `xp_events`, or 'all'); top 50 + your own
  row; only first name + last initial, class, streak, XP. Opened from the
  🏆 card on Home and the Profile screen. The QUIZ RESULTS page ends with
  "THIS WEEK'S LEADERBOARD" (logged-in only): top 3 + you with 2 above and
  3 below, this quiz's XP already added (`leaderboardWithXp`, because the
  server records it after Continue), "You moved up N places! 🎉", and
  "See full leaderboard →". `LeaderboardRow` is the shared row widget. Learn opens at the next
  unfinished lesson; Profile lists lessons done and saved.
- LEGAL (Play Store step 1): `lib/data/legal.dart` (`privacyPolicy`,
  `termsOfUse`, `legalUpdated`, `supportEmail` = 'jaknow60@gmail.com', the
  user's public support address; after changing it rerun legal_to_web) shown by `legal_screen.dart`
  (`LegalScreen.open`, `LegalLinks` at the end of Profile; Sign up's
  links). Publisher name: "JaKnow" (the user works alone; a personal Play
  account). English only. If the app collects something new, update the
  Privacy Policy first. JaKnow is for EVERYONE who wants better GK, not
  child-centred (the user's choice); the under-18 parent/guardian line stays
  (India's DPDP Act). Must stay true: other users see only first name +
  last initial, class, streak, XP; AI providers Groq + Gemini get the
  question + recent chat; Supabase in Mumbai.
- DELETE MY ACCOUNT (Play Store step 2, done): Profile → "Delete my
  account" (red link under Log out, key delete-account) → "Delete your
  account?" box (keys delete-account-cancel / -confirm, "Delete forever")
  → `Backend.deleteAccount()`: removes the photo from the `avatars` bucket
  (storage can't be deleted from SQL), then `delete_my_account()`
  (`supabase/delete_account.sql`, applied; security definer, logged-in
  users only): leaves every group (empty groups deleted), deletes the
  auth.users row, and every user table goes with it by ON DELETE CASCADE
  (a NEW user table must reference auth.users ON DELETE CASCADE too).
  Then Welcome + "Your account has been deleted." Phone-only data
  (mistakes, best scores) stays until uninstall, as the policy says.
  The Play Console also asks for a WEB link for deletion requests: needed
  at step 6 (store listing). Test: `test/delete_account_test.dart`.
- PLAN (the user's order; NOW the user wants the new ideas 7-10 first,
  then Play Store steps 2-6): Play Store steps 1 Terms + Privacy (done),
  2 "Delete my account" (done), 3 app ID `in.jaknow.app` (done: Android applicationId + namespace,
  MainActivity/widget in `in/jaknow/app/` (Kotlin writes it `` `in`.jaknow.app ``),
  iOS bundle id; the Google login link stays `com.example.jaknow://login-callback`
  on purpose, it is only a return link, so Supabase/Google settings didn't change),
  4 signing key (done in code: `android/app/build.gradle.kts` reads
  `android/key.properties` if it exists, else signs with the debug key; the
  user makes the key on their PC, steps in `PLAY_STORE.md`; key.properties
  and *.jks are git-ignored, never committed or asked for in chat), 5 newer
  Android build tools (done: targetSdk 36, AGP 9.1.1, Gradle 9.3.1; the user
  updates the SDK command-line tools in Android Studio; the KGP/builtInKotlin
  warning is left on purpose, changing it breaks plugins; the user built a
  signed .aab on their PC), 6 store listing (in parts: 6a listing text done in `PLAY_LISTING.md`,
  6b public pages (done): `docs/` on GitHub Pages (main branch, /docs),
  LIVE at https://nehadagar721-seh.github.io/Jaknow/ (CAPITAL J: the repo is
  named "Jaknow" now and Pages paths are case-sensitive; the user's choice
  after a rename back to lowercase didn't stick) =
  home (a full landing page: hero with Boojho, stats, features, the store
  screenshots, who it's for, FAQ; `playStoreLive` in the tool turns the
  "Coming soon on Google Play" buttons into store links once live; pictures
  in docs/img made from store/ and assets/boojho), privacy/, terms/,
  delete-account/, MADE from lib/data/legal.dart by
  `dart run tool/legal_to_web.dart` (rerun after any legal change or after
  filling supportEmail; test/legal_web_test.dart fails if out of date),
  6c pictures in `store/` (icon-512.png from assets/icon/app_icon.png;
  feature-graphic.png 1024x500 drawn in HTML: logo, tagline, Boojho on an
  amber circle; screenshots = the user's phone shots framed to 1080x1920
  with a caption, Play rejects > 2:1), 6d Play Console form answers (done) in `PLAY_FORMS.md`: App access
  test account (the user makes it), no ads, IARC, target age 13+ (Families
  policy avoided; AI chat would need changes for under-13), Data safety, 6e developer account + upload + closed test of 12 testers for 14 days); then new ideas 7 My mistakes (done),
  8 dark mode (done), 9 animated Boojho (done), 10 home screen widget (done, Android).
- PROMOTION (the user's choice, Jan 2027; stages: 1 tester campaign, 2 daily
  GK posts, 3 launch + optional paid ads, which only work once the app is
  live). Stage 1 done in `promo/testers/`: `whatsapp-status.png` (1080x1920),
  `poster.png` (A4, QR = mailto jaknow60@gmail.com "I want to test JaKnow"),
  `MESSAGES.md` (ask / join-link / day-7 messages, English + Hindi). Made as
  HTML pages with Google Fonts and screenshotted with Playwright. Claude
  never posts or messages people for the user.
  Stage 2 done in `promo/daily/`: 30 days of GK posts (1080x1080 jpg,
  `en/` + `hi/`, `day-NN-question` / `day-NN-answer`), `POSTING.md`
  (how to post, reel ideas, captions per day). Made by
  `flutter test tool/gk_posts_export.dart` (picks short, self-contained
  questions from GK + BKJ courses in both languages → `questions.json`)
  then `node tool/gk_posts_draw.js` (answers shuffled by a fixed seed).
- MY MISTAKES (new idea 7, done): `lib/data/mistakes.dart` `MistakeBook`
  (on the phone, 'my_mistakes', whole questions as JSON, max 100, oldest
  dropped). QuizScreen's `_pick` calls `MistakeBook.answered(q, right:)`
  for EVERY quiz that uses QuizScreen (daily, lesson, picture, mistakes):
  wrong = kept (moved to newest), right = removed. Same question = same
  text + right answer + picture (answer order may differ). Home: amber
  "📝 My mistakes · N to fix" strip (key mistakes-strip, `_MistakesStrip`)
  under the quiz card, only while N > 0 (`MistakeBook.count`); tap =
  practice round of up to 10, oldest first, shuffled (`round()`), practice
  only (no XP). Tests call `MistakeBook.reset()`.
- DARK MODE (new idea 8, done; the user's choice: 📱 Same as phone (default)
  / ☀️ Light / 🌙 Dark, Profile → Study settings, keys appearance-system/
  -light/-dark). `lib/theme/appearance.dart` `Appearance` (saved on the
  phone as 'appearance', loaded in main; follows the phone's brightness)
  sets `AppColors.isDark`; main.dart then redraws every element in place
  (`_redrawEverything`, screens stay open). AppColors are now GETTERS (day
  or night value), so they can't be used in `const` widgets. RULES for new
  code: white CARDS/boxes = `AppColors.card`; `AppColors.white` is ALWAYS
  white (text/icons on coloured backgrounds); `AppColors.ink` is the main
  TEXT colour (light at night); a dark background that must stay dark
  (Speed round card, picked chip, dark button) = `AppColors.inkSurface`;
  text/icons ON AMBER = `AppColors.onAmber` (always dark). Hard-coded light
  colours need a night version (`AppColors.isDark ? … : …`). Tests:
  `Appearance.reset()`.
- ANIMATED BOOJHO (new idea 9, done; the user's choice: FREE, in code, no
  Masko package: masko_player 0.1.25 needs AGP built-in Kotlin, which our
  android.builtInKotlin=false blocks, and the animations would have to be
  made on masko.ai first). `BoojhoMood` in `widgets/boojho.dart`: normal,
  happy (^ ^ eyes, two hops, twinkling stars), sad (worried eyebrows,
  frown, sweat drop, droop), thinking (one eyebrow up, "hmm" mouth, "…"
  thought bubble, tilt), sleepy (closed eyes, "o" mouth, floating z z z,
  slow breathing), wave (👋 rocking by his head). `Boojho(mood:)` and
  `BoojhoAvatar(mood:)`; `BoojhoFacePainter` paints the face, `_MoodExtras`
  the things around him (avatar: outside the circle), `moodMove` the body
  move, played once per mood change (`_MoodEntrance`, none with "reduce
  motion"). The talking mouth wins while he speaks. Used in: Quiz (right =
  happy, wrong = sad), chat header (thinking while `_thinking`), Home (wave
  for 3 s on open; sleepy after `HomeScreen.dozeAfter` = 40 s with no
  touch; a touch = wave then normal), Welcome (wave 4 s), quiz results
  (happy if half or more right). Test: `test/boojho_moods_test.dart`.
- HOME SCREEN WIDGET (new idea 10, done; ANDROID ONLY: an iPhone widget
  needs Xcode on a Mac, the user works on Windows). Package `home_widget`
  0.11.0 (applies kotlin-android itself when builtInKotlin=false).
  `lib/services/home_widget_sync.dart` `JaKnowWidget.update(streak,
  doneToday, fact)` saves the words in the app's language ('streak_text',
  'no_streak_text', 'done_text', 'todo_text', 'fact_title', 'fact',
  'last_done_day' = India date of the last daily quiz) and redraws it;
  Home calls it when today's fun fact loads and after a daily quiz
  (`_updateWidget`). Android side: `android/app/src/main/java/in/jaknow/
  app/JaKnowWidgetProvider.java` (Java, reads SharedPreferences
  'HomeWidgetPreferences'; works out the India date itself, so after
  midnight it shows "quiz is waiting" and a lapsed streak without the
  app), `res/layout/jaknow_widget.xml` (indigo card: Boojho's face
  `drawable-nodpi/widget_boojho.png`, streak, quiz line, 💡 fact),
  `res/xml/jaknow_widget_info.xml` (4x2, resizable, hourly refresh),
  receiver in AndroidManifest. Tap = open the app.
  Test: `test/home_widget_test.dart`.
- The design files are 390 px wide phone screens (screenshots at 2x).

## Design
- Reference screenshots are in `design/`. Check them before building a screen.
- Style: minimal and bright.

| Name   | Hex       | Use                       |
|--------|-----------|---------------------------|
| cream  | `#F7F1E3` | page background           |
| ink    | `#14162B` | main text                 |
| indigo | `#3236C4` | primary / brand, the "जा" |
| amber  | `#FFB81F` | accent, highlights        |
| white  | `#FFFFFF` | cards                     |
| muted  | `#5B5F78` | secondary text            |

Fonts (via the `google_fonts` package, **pinned to `^8.0.0`**: version 9 uses the new
`material_ui` package and clashes with `package:flutter/material.dart`, which our code uses):
- Fraunces for headings
- Plus Jakarta Sans for body text
- Noto Serif Devanagari for the Hindi "जा"
