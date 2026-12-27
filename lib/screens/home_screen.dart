import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/mistakes.dart';
import '../data/daily_quiz.dart';
import '../data/fun_fact.dart';
import '../data/on_this_day.dart';
import '../data/hindi/hindi_content.dart';
import '../data/library.dart';
import '../data/study_levels.dart';
import '../services/home_widget_sync.dart';
import '../services/backend.dart';
import '../services/library_service.dart';
import '../services/picture_service.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/boojho.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/coming_soon.dart';
import '../widgets/jaknow_logo.dart';
import '../widgets/streak_pill.dart';
import 'boojho_chat_screen.dart';
import 'class_screen.dart';
import 'leaderboard_screen.dart';
import 'lesson_screen.dart';
import 'library_screen.dart';
import 'news_screen.dart';
import 'picture_quiz_screen.dart';
import 'profile_screen.dart';
import 'quiz_screen.dart';
import 'speed_round_screen.dart';
import 'who_am_i_screen.dart';
import 'quiz_mix_screen.dart';
import 'on_this_day_screen.dart';
import 'map_game_screen.dart';
import 'challenge_screen.dart';
import 'story_screen.dart';
import '../data/chat_stories.dart';
import 'chat_story_screen.dart';
import 'paheli_screen.dart';
import '../data/avatars.dart';
import '../l10n/language.dart';
import '../services/reminders.dart';

/// Opens Home and removes the intro/sign-up screens behind it, so the
/// back button doesn't lead back into them.
/// [openTab] ('Quiz', 'News', 'Learn', 'Boojho', …) also opens that part
/// of the app straight away, on top of Home.
void openHome(
  BuildContext context, {
  String? name,
  int dailyGoal = 5,
  String? openTab,
}) {
  BoojhoVoice.instance.stop();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) =>
          HomeScreen(name: name, dailyGoal: dailyGoal, openTab: openTab),
    ),
    (route) => false,
  );
}

/// After logging in (phone or Google): pick a class first if that was
/// never done (e.g. a brand-new Google account), otherwise go Home.
void openAfterLogin(BuildContext context, Profile profile) {
  if (profile.studentClass.isEmpty) {
    BoojhoVoice.instance.stop();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => ClassScreen(name: profile.firstName)),
      (route) => false,
    );
  } else {
    openHome(context, name: profile.firstName, dailyGoal: profile.dailyGoal);
  }
}

/// The main screen: streak, Boojho, today's quiz and the topics.
///
/// Boojho is interactive here: tap him, your streak or a topic, or type a
/// question, and he answers out loud (his bubble shows what he's saying).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.name, this.dailyGoal = 5, this.openTab});

  /// With no touch for this long, Boojho dozes off (😴 z z z).
  static Duration dozeAfter = const Duration(seconds: 40);

  /// Open this part of the app ('Quiz', 'News', 'Learn', 'Boojho', …) as
  /// soon as Home appears (from the feature cards). null = just Home.
  final String? openTab;

  /// The user's first name, if we know it (from sign-up).
  final String? name;

  /// How many questions a day the user chose (5, 10 or 15).
  final int dailyGoal;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  final BoojhoVoice _voice = BoojhoVoice.instance;
  final _askController = TextEditingController();

  // Progress comes from the saved profile. Someone who skipped sign-up
  // gets a streak that only lasts while the app is open.
  int _guestStreak = 0;
  bool _guestDoneToday = false;

  Profile? get _profile => Backend.instance.currentProfile;
  int get _streakDays =>
      _profile?.currentStreak(DateTime.now()) ?? _guestStreak;
  bool get _doneToday => _profile?.doneOn(DateTime.now()) ?? _guestDoneToday;
  String get _levelName => _profile?.level ?? 'Intermediate';
  int get _level => levelNumber(_levelName);
  int get _dailyGoal => _profile?.dailyGoal ?? widget.dailyGoal;

  /// "1 day" or "7 days".
  String get _daysText =>
      _streakDays == 1 ? tr('1 day') : tr('{n} days', {'n': _streakDays});

  /// "5 Foundation questions", "5 easy questions", "5 exam-style questions".
  String get _questionsText => switch (_levelName) {
    'Beginner' => tr('{n} easy questions', {'n': _dailyGoal}),
    'Exam ready' => tr('{n} exam-style questions', {'n': _dailyGoal}),
    _ => tr('{n} Foundation questions', {'n': _dailyGoal}),
  };

  /// What Boojho is saying right now (shown in his card).
  late String _boojhoLine = _welcomeLine();
  int _nextTip = 0;

  static List<String> get _tips => [
    tr('Here’s a tip: ten minutes every day beats one long hour once a week.'),
    tr('Did you know? Reading the news out loud helps you remember it.'),
    tr('When a question is hard, take a guess. Mistakes help you learn!'),
    tr('Try a different topic today. Variety keeps your mind sharp.'),
  ];

  /// "Good morning", "Good afternoon" or "Good evening", by the clock.
  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return tr('Good morning');
    if (hour < 17) return tr('Good afternoon');
    return tr('Good evening');
  }

  String _welcomeLine() {
    final name = widget.name;
    final hello = name == null
        ? tr('Namaste!')
        : tr('Namaste, {name}!', {'name': name});
    return tr('{hello} {questions} are ready. Warm up first?', {
      'hello': hello,
      'questions': _questionsText,
    });
  }

  @override
  void initState() {
    super.initState();
    // The first time Home opens: ask to allow reminders (notifications).
    Reminders.instance.askPermissionOnce();
    // Fetch the newest pictures in the background for the daily quiz.
    PictureService.instance.load();
    MistakeBook.load(); // how many "My mistakes" are waiting
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tab = widget.openTab;
      if (tab != null) {
        _setMood(BoojhoMood.normal); // starts his "doze off" clock
        _onTab(tab); // straight to what the user tapped, no greeting
        return;
      }
      // 👋 Boojho waves hello, then stands normally.
      _setMood(
        BoojhoMood.wave,
        then: const Duration(seconds: 3),
        next: BoojhoMood.normal,
      );
      // Spoken greeting is a little longer than the written one.
      final name = widget.name == null ? '' : ', ${widget.name}';
      _voice.say(
        '$_greeting$name! '
        '${_streakDays > 0 ? tr('You’re on a {n} day streak.', {'n': _streakDays}) : tr('Let’s start your streak today!')} '
        '${tr('{questions} are ready. Shall we warm up first?', {'questions': _questionsText})}',
      );
    });
  }

  @override
  void dispose() {
    _moodTimer?.cancel();
    _voice.stop();
    _clock.dispose();
    _askController.dispose();
    super.dispose();
  }

  /// Boojho shows [line] in his bubble and says it out loud ([asked]: the
  /// user tapped to hear it, so he speaks even when he doesn't talk by
  /// himself).
  void _boojhoSays(String line, {bool asked = false}) {
    setState(() => _boojhoLine = line);
    asked ? _voice.sayNow(line) : _voice.say(line);
  }

  void _onBoojhoTapped() {
    _boojhoSays(_tips[_nextTip]);
    _nextTip = (_nextTip + 1) % _tips.length;
  }

  void _onStreakTapped() {
    if (_streakDays == 0) {
      _boojhoSays(
        tr('Finish today’s {n} questions to start your streak!', {
          'n': _dailyGoal,
        }),
      );
      return;
    }
    if (_doneToday) {
      _boojhoSays(
        tr('{days} in a row! Today is done. See you tomorrow!', {
          'days': _daysText,
        }),
      );
      return;
    }
    _boojhoSays(
      tr('{days} in a row! Finish today’s {n} questions to make it {next}.', {
        'days': _daysText,
        'n': _dailyGoal,
        'next': _streakDays + 1,
      }),
    );
  }

  void _onAsk() {
    final question = _askController.text.trim();
    FocusScope.of(context).unfocus();
    if (question.isEmpty) {
      _boojhoSays(tr('Type a question in the box and I’ll do my best!'));
      return;
    }
    _askController.clear();
    _openChat(question);
  }

  /// Opens the chat with Boojho, optionally asking [question] straight away.
  Future<void> _openChat([String? question]) async {
    _voice.stop();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BoojhoChatScreen(firstQuestion: question),
      ),
    );
  }

  /// Opens today's quiz, then Boojho reacts to the score.
  Future<void> _openQuiz() async {
    _voice.stop();
    // Today's questions come from the Library: new every day, matched to
    // the student's class and level.
    List<Course> courses;
    try {
      courses = await LibraryService.instance.courses();
    } catch (_) {
      courses = coursesInLanguage(builtInCourses);
    }
    if (!mounted) return;
    final questions = dailyQuiz(
      courses: courses,
      level: _levelName,
      studentClass: _profile?.studentClass ?? '',
      count: _dailyGoal, // 5, 10 or 15, from the student's settings
      pictures: picturesForGoal(_dailyGoal), // 1 or 2 picture questions
      sets: PictureService.instance.current, // newest pictures from the server
    );
    final score = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        // The quiz adds today to the streak itself, so if today is already
        // done, give it yesterday's number.
        builder: (_) => QuizScreen(
          questions: questions,
          level: _level,
          levelName: _levelName,
          streakDays: _doneToday ? _streakDays - 1 : _streakDays,
          xpBefore: (_profile?.xp ?? 0) % xpPerLevel,
          // XP only for the first daily quiz of the day.
          xpForScore: (correct) =>
              _doneToday ? 0 : correct * xpPerCorrectAnswer,
        ),
      ),
    );
    if (!mounted) return;
    if (score == null) {
      _boojhoSays(tr('No problem. The quiz will be here when you’re ready.'));
      return;
    }
    // Save the result: XP, streak and today's date.
    final wasDoneToday = _doneToday;
    if (_profile != null) {
      try {
        await Backend.instance.recordQuiz(
          correct: score,
          total: questions.length,
        );
      } on BackendException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } else if (!wasDoneToday) {
      _guestStreak++;
      _guestDoneToday = true;
    }
    if (!mounted) return;
    setState(() {}); // redraw with the new streak
    _updateWidget(); // the home screen widget too
    _refreshRank();

    // 🧩 Paheli time pops up after the first daily quiz of the day.
    if (await PaheliDays.showToday()) {
      if (!mounted) return;
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const PaheliScreen()));
      if (!mounted) return;
      _scrollToQuizCard(); // back where the quiz was, not the top of Home
    }

    // The results screen already told them the score.
    if (wasDoneToday) {
      _boojhoSays(
        tr(
          'Nice practice! XP counts for the first quiz each day. '
          'Your streak is still {days}.',
          {'days': _daysText},
        ),
      );
      return;
    }
    _boojhoSays(
      tr(
        'Your streak is now {days}! I’ll have new questions for you tomorrow.',
        {'days': _daysText},
      ),
    );
  }

  /// Boojho's mood on Home: he waves hello when Home opens, and dozes off
  /// (😴 z z z) after [HomeScreen.dozeAfter] with no touch.
  BoojhoMood _mood = BoojhoMood.normal;
  Timer? _moodTimer;

  void _setMood(BoojhoMood mood, {Duration? then, BoojhoMood? next}) {
    if (!mounted) return;
    setState(() => _mood = mood);
    _moodTimer?.cancel();
    _moodTimer = Timer(then ?? HomeScreen.dozeAfter, () {
      _setMood(next ?? BoojhoMood.sleepy);
    });
  }

  /// A touch: wake him up if he was dozing, and start the clock again.
  void _wakeBoojho() {
    if (_mood == BoojhoMood.sleepy) {
      _setMood(
        BoojhoMood.wave,
        then: const Duration(seconds: 2),
        next: BoojhoMood.normal,
      );
      return;
    }
    if (_mood == BoojhoMood.normal) _setMood(BoojhoMood.normal);
  }

  /// Finds the daily quiz card, so Home can scroll back to it.
  final _quizCardKey = GlobalKey();

  /// Scrolls Home so the quiz card (and My mistakes under it) is in view.
  void _scrollToQuizCard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final card = _quizCardKey.currentContext;
      if (card == null || !card.mounted) return;
      Scrollable.ensureVisible(
        card,
        alignment: 0.1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    });
  }

  /// The 📝 strip: practise the questions you got wrong. Each one answered
  /// right leaves the list (the quiz tells [MistakeBook]).
  Future<void> _openMistakes() async {
    _voice.stop();
    final questions = await MistakeBook.round();
    if (!mounted || questions.isEmpty) return;
    final profile = Backend.instance.currentProfile;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          questions: questions,
          streakDays: profile?.currentStreak(DateTime.now()) ?? 0,
          practiceTitle: tr('Mistakes practised!'),
        ),
      ),
    );
    if (!mounted) return;
    if (MistakeBook.count.value == 0) {
      _boojhoSays(tr('All your mistakes are fixed. Shabash!'));
    }
  }

  /// The 🧩 strip: everyday pahelis any time (more after each 7).
  Future<void> _openPahelis() async {
    _voice.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const PaheliScreen.anyTime()));
  }

  /// Opens the profile; redraw afterwards in case anything changed there.
  Future<void> _openProfile() async {
    _voice.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
    if (mounted) setState(() {});
    _refreshRank();
  }

  /// Opens Current affairs. If the user taps the Quiz tab there,
  /// it closes with 'Quiz' and we open the quiz from here.
  Future<void> _openNews() async {
    _voice.stop();
    final tab = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const NewsScreen()));
    if (!mounted) return;
    if (tab != null) _onTab(tab); // another tab was tapped there
  }

  Future<void> _openPictures() async {
    _voice.stop();
    final tab = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const PictureQuizScreen()),
    );
    if (!mounted) return;
    if (tab != null) _onTab(tab);
  }

  void _onTab(String label) => switch (label) {
    'Quiz' => _openQuiz(),
    'News' => _openNews(),
    'Pictures' => _openPictures(),
    'Learn' => _openLessons(),
    'Boojho' => _openChat(),
    _ => showComingSoon(context, label),
  };

  /// A topic chip: Boojho says a line, and the Library opens on that topic.
  void _onTopicTapped(_Topic topic) {
    _boojhoSays('${tr(topic.name)}! ${tr(topic.boojhoLine)}');
    _openLessons(topic.name);
  }

  /// Opens the first History lesson (the only course so far).
  /// Opens the Library (optionally already searching for [query]).
  Future<void> _openLessons([String query = '']) async {
    _voice.stop();
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LibraryScreen(initialQuery: query)),
    );
    _refreshRank(); // lesson XP may have changed the leaderboard
  }

  /// Your best speed-round score (saved on this phone).
  late Future<int> _speedBest = SpeedBest.load();

  /// ⚡ 60-second speed round, with questions from the student's lessons.
  Future<void> _openSpeedRound() async {
    _voice.stop();
    List<Course> courses;
    try {
      courses = await LibraryService.instance.courses();
    } catch (_) {
      courses = coursesInLanguage(builtInCourses);
    }
    if (!mounted) return;
    final questions = speedRoundQuestions(
      courses: courses,
      level: _levelName,
      studentClass: _profile?.studentClass ?? '',
    );
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SpeedRoundScreen(questions: questions)),
    );
    if (!mounted) return;
    setState(() {
      _speedBest = SpeedBest.load();
    });
  }

  /// Your best "Who am I?" score (saved on this phone).
  late Future<int> _whoBest = WhoAmIBest.load();

  /// 🕵️ "Who am I?" puzzles: guess from clues.
  Future<void> _openWhoAmI() async {
    _voice.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const WhoAmIScreen()));
    if (!mounted) return;
    setState(() {
      _whoBest = WhoAmIBest.load();
    });
  }

  /// Your best Quiz mix score (saved on this phone).
  late Future<int> _mixBest = QuizMixBest.load();

  /// 🎲 Quiz mix: true or false, put in order, match the pairs.
  Future<void> _openQuizMix() async {
    _voice.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const QuizMixScreen()));
    if (!mounted) return;
    setState(() {
      _mixBest = QuizMixBest.load();
    });
  }

  /// 📅 On this day in history: guess the year.
  void _openOnThisDay() {
    _voice.stop();
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const OnThisDayScreen()));
  }

  /// Your best map game score (saved on this phone).
  late Future<int> _mapBest = MapGameBest.load();

  /// 🗺️ Map game: tap the right state.
  Future<void> _openMapGame() async {
    _voice.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const MapGameScreen()));
    if (!mounted) return;
    setState(() {
      _mapBest = MapGameBest.load();
    });
  }

  Future<void> _openChallenge() async {
    _voice.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ChallengeScreen()));
  }

  /// Today's "Did you know?" fact (from the Library's lessons).
  late final Future<FunFact?> _funFact = _loadFunFact();

  Future<FunFact?> _loadFunFact() async {
    List<Course> courses;
    try {
      courses = await LibraryService.instance.courses();
    } catch (_) {
      courses = coursesInLanguage(builtInCourses);
    }
    final fact = funFactFor(courses: courses);
    _todaysFact = fact?.text;
    _updateWidget();
    return fact;
  }

  String? _todaysFact;

  /// The home screen widget shows the streak, today's quiz and the fact.
  void _updateWidget() => JaKnowWidget.update(
    streak: _streakDays,
    doneToday: _doneToday,
    fact: _todaysFact,
  );

  /// Opens the lesson that today's fun fact comes from.
  Future<void> _openFactLesson(FunFact fact) async {
    _voice.stop();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            LessonScreen(lessons: fact.course.lessons, index: fact.lessonIndex),
      ),
    );
    _refreshRank();
  }

  /// 📖 Which "You were there" stories this phone has watched.
  late Future<Set<String>> _seenStories = SeenStories.load();

  Future<void> _openStory(ChatStory story) async {
    _voice.stop();
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ChatStoryScreen(story: story)),
    );
    if (!mounted) return;
    setState(() {
      _seenStories = SeenStories.load();
    });
    if (result == 'lesson') await _openLessonById(story.lessonId);
  }

  /// Opens a lesson from anywhere in the Library, found by its id.
  Future<void> _openLessonById(String id) async {
    List<Course> courses;
    try {
      courses = await LibraryService.instance.courses();
    } catch (_) {
      courses = coursesInLanguage(builtInCourses);
    }
    for (final course in courses) {
      final i = course.lessons.indexWhere((l) => l.id == id);
      if (i < 0) continue;
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => LessonScreen(lessons: course.lessons, index: i),
        ),
      );
      _refreshRank();
      return;
    }
  }

  /// Your league and place in its group this week (for the 🏆 card).
  late Future<League?> _myRank = _loadRank();

  Future<League?> _loadRank() async {
    if (_profile == null) return null;
    try {
      return await Backend.instance.myLeague();
    } on BackendException {
      return null;
    }
  }

  void _refreshRank() {
    if (!mounted) return;
    // Curly braces: setState must not hand back the (unfinished) Future.
    setState(() {
      _myRank = _loadRank();
    });
  }

  Future<void> _openLeaderboard() async {
    _voice.stop();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const LeaderboardScreen()));
    _refreshRank();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamLight,
      bottomNavigationBar: AppBottomBar(selected: 'Home', onTap: _onTab),
      // Any touch wakes Boojho up (and restarts his "doze off" clock).
      body: Listener(
        onPointerDown: (_) => _wakeBoojho(),
        child: SafeArea(
          bottom: false,
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.translucent,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const JaKnowLogo(size: 21),
                      const Spacer(),
                      _ProfileButton(
                        initial: _profile?.firstName.characters.firstOrNull,
                        avatar: _profile?.avatar ?? '',
                        onTap: _openProfile,
                      ),
                      const SizedBox(width: 9),
                      StreakPill(days: _streakDays, onTap: _onStreakTapped),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _greeting,
                    style: AppTextStyles.subtitle.copyWith(fontSize: 14.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr('Ready to sharpen your mind?'),
                    style: AppTextStyles.display.copyWith(fontSize: 24.5),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<Set<String>>(
                    future: _seenStories,
                    builder: (context, snapshot) => _StoriesRow(
                      seen: snapshot.data ?? const {},
                      onOpen: _openStory,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StreakCard(
                    days: _streakDays,
                    goal: _dailyGoal,
                    doneToday: _doneToday,
                    onTap: _onStreakTapped,
                  ),
                  const SizedBox(height: 13),
                  ValueListenableBuilder<bool>(
                    valueListenable: _voice.isSpeaking,
                    builder: (context, speaking, _) => _BoojhoCard(
                      line: _boojhoLine,
                      animation: _clock,
                      isSpeaking: speaking,
                      // While he talks his face stays awake.
                      mood: speaking && _mood == BoojhoMood.sleepy
                          ? BoojhoMood.normal
                          : _mood,
                      askController: _askController,
                      onBoojhoTap: _onBoojhoTapped,
                      onAsk: _onAsk,
                    ),
                  ),
                  const SizedBox(height: 13),
                  _QuizCard(
                    key: _quizCardKey,
                    level: _level,
                    label: quizLabel(_levelName),
                    goal: _dailyGoal,
                    onTap: _openQuiz,
                  ),
                  ValueListenableBuilder<int>(
                    valueListenable: MistakeBook.count,
                    builder: (context, n, _) => n == 0
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: _MistakesStrip(
                              count: n,
                              onTap: _openMistakes,
                            ),
                          ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    tr('🎮 PLAY'),
                    key: const Key('play-section'),
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.muted,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<int>(
                    future: _speedBest,
                    builder: (context, snapshot) => _SpeedRoundCard(
                      best: snapshot.data ?? 0,
                      onTap: _openSpeedRound,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<List<int>>(
                    future: Future.wait([_whoBest, _mixBest, _mapBest]),
                    builder: (context, snapshot) {
                      final best = snapshot.data ?? const [0, 0, 0];
                      String bestOr(int n, String text) =>
                          n > 0 ? tr('Best: {n}', {'n': n}) : text;
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _PlayTile(
                                  key: const Key('who-am-i-card'),
                                  emoji: '🕵️',
                                  title: tr('Who am I?'),
                                  subtitle: bestOr(
                                    best[0],
                                    tr('Guess from clues'),
                                  ),
                                  colour: AppColors.indigo,
                                  onTap: _openWhoAmI,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _PlayTile(
                                  key: const Key('quiz-mix-card'),
                                  emoji: '🎲',
                                  title: tr('Quiz mix'),
                                  subtitle: bestOr(
                                    best[1],
                                    tr('True/false and more'),
                                  ),
                                  colour: AppColors.success,
                                  onTap: _openQuizMix,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _PlayTile(
                                  key: const Key('challenge-card'),
                                  emoji: '⚔️',
                                  title: tr('Challenge a friend'),
                                  subtitle: tr('On WhatsApp'),
                                  colour: AppColors.whatsApp,
                                  onTap: _openChallenge,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _PlayTile(
                                  key: const Key('map-game-card'),
                                  emoji: '🗺️',
                                  title: tr('Map game'),
                                  subtitle: bestOr(
                                    best[2],
                                    tr('Find the states'),
                                  ),
                                  colour: AppColors.amber,
                                  textColour: AppColors.onAmber,
                                  onTap: _openMapGame,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  FutureBuilder<FunFact?>(
                    future: _funFact,
                    builder: (context, snapshot) {
                      final fact = snapshot.data;
                      if (fact == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: _FunFactCard(
                          fact: fact,
                          onListen: () => _boojhoSays(
                            '${tr('Did you know?')} ${fact.text}',
                            asked: true,
                          ),
                          onRead: () => _openFactLesson(fact),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _OnThisDayCard(onTap: _openOnThisDay),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SmallCard(
                          icon: Icons.feed_outlined,
                          title: tr('Current affairs'),
                          subtitle: tr('5 updates today'),
                          onTap: _openNews,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: _SmallCard(
                          icon: Icons.school_outlined,
                          title: tr('Learn topics'),
                          subtitle: tr('Guided by Boojho'),
                          onTap: _openLessons,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<League?>(
                    future: _myRank,
                    builder: (context, snapshot) => _LeaderboardCard(
                      league: snapshot.data,
                      signedIn: _profile != null,
                      onTap: _openLeaderboard,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _PaheliStrip(onTap: _openPahelis),
                  const SizedBox(height: 22),
                  Text(
                    tr('BROWSE TOPICS'),
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.muted,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _TopicChips(onTap: _onTopicTapped),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- A white card with a soft border (used several times) ----------

BoxDecoration _cardDecoration({double radius = 24}) => BoxDecoration(
  color: AppColors.card,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: AppColors.cardBorder, width: 1.2),
);

// ---------- Streak card with the week's circles ----------

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.days,
    required this.goal,
    required this.doneToday,
    required this.onTap,
  });

  final int days;
  final int goal;
  final bool doneToday;
  final VoidCallback onTap;

  // Monday = 1 … Sunday = 7, like DateTime.weekday.
  static List<String> get _letters => Language.isHindi
      ? const ['सो', 'मं', 'बु', 'गु', 'शु', 'श', 'र']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    // The six days before today, then today.
    final today = DateTime.now();
    // How many of the past six days belong to the streak.
    final pastStreakDays = doneToday ? days - 1 : days;
    final pastDays = [
      for (var i = 6; i >= 1; i--)
        (
          _letters[today.subtract(Duration(days: i)).weekday - 1],
          i <= pastStreakDays,
        ),
    ];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        decoration: _cardDecoration(),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        days == 0
                            ? tr('Start your streak')
                            : tr('{n}-day streak', {'n': days}),
                        style: AppTextStyles.display.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        doneToday
                            ? tr('Done for today. See you tomorrow!')
                            : tr(
                                'Finish {n} questions today to keep it alive',
                                {'n': goal},
                              ),
                        style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.local_fire_department_rounded,
                    color: AppColors.onAmber,
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (letter, done) in pastDays)
                  _DayDot(label: letter, done: done),
                _DayDot(label: 'Today', done: doneToday),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One day: a filled amber circle (done) or a dashed indigo one (today).
class _DayDot extends StatelessWidget {
  const _DayDot({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox.square(
          dimension: 30,
          // Done: amber. Today, not done yet: dashed indigo ring.
          // A missed past day: a plain grey circle.
          child: done
              ? DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    shape: BoxShape.circle,
                  ),
                )
              : label == 'Today'
              ? CustomPaint(painter: _DashedCirclePainter())
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.track,
                    shape: BoxShape.circle,
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          tr(label),
          // "Today" is always indigo, the other days grey.
          style: label == 'Today'
              ? AppTextStyles.link.copyWith(fontSize: 13)
              : AppTextStyles.subtitle.copyWith(fontSize: 12.5),
        ),
      ],
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.indigo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final rect = Offset.zero & size;
    const dashes = 12;
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      // Draw half of each slice, leaving a gap: a dashed ring.
      canvas.drawArc(rect.deflate(1), i * sweep, sweep * 0.5, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) => false;
}

// ---------- Boojho's card ----------

class _BoojhoCard extends StatelessWidget {
  const _BoojhoCard({
    required this.line,
    required this.animation,
    required this.isSpeaking,
    required this.askController,
    required this.onBoojhoTap,
    required this.onAsk,
    this.mood = BoojhoMood.normal,
  });

  /// Waving hello, dozing off when the phone is left alone…
  final BoojhoMood mood;
  final String line;
  final Animation<double> animation;
  final bool isSpeaking;
  final TextEditingController askController;
  final VoidCallback onBoojhoTap;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 16, 16, 16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          // Tap Boojho for a tip.
          GestureDetector(
            onTap: onBoojhoTap,
            child: Tooltip(
              message: tr('Tap Boojho for a tip'),
              child: SizedBox(
                width: 84,
                height: 125,
                child: Boojho(
                  animation: animation,
                  isSpeaking: isSpeaking,
                  background: false,
                  mood: mood,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('BOOJHO · YOUR AI GUIDE'),
                  style: AppTextStyles.label.copyWith(letterSpacing: 0.8),
                ),
                const SizedBox(height: 6),
                // AnimatedSwitcher fades between Boojho's lines.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    line,
                    key: ValueKey(line),
                    style: AppTextStyles.speech.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _AskField(controller: askController, onAsk: onAsk),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Ask Boojho anything" box with a round amber send button.
class _AskField extends StatelessWidget {
  const _AskField({required this.controller, required this.onAsk});

  final TextEditingController controller;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: AppTextStyles.fieldText,
      textInputAction: TextInputAction.send,
      onSubmitted: (_) => onAsk(),
      decoration: InputDecoration(
        hintText: tr('Ask Boojho anything'),
        fillColor: AppColors.creamLight,
        contentPadding: const EdgeInsets.fromLTRB(18, 14, 4, 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(26),
          borderSide: BorderSide(color: AppColors.cardBorder, width: 1.2),
        ),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(4),
          child: Material(
            color: AppColors.amber,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onAsk,
              child: SizedBox.square(
                dimension: 40,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.onAmber,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- "Take today's quiz" ----------

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    super.key,
    required this.level,
    required this.label,
    required this.goal,
    required this.onTap,
  });

  final int level;

  /// 'Basics', 'Foundation' or 'Exam prep'.
  final String label;
  final int goal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.amber,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Take today’s quiz'),
                      style: AppTextStyles.display.copyWith(
                        fontSize: 21,
                        color: AppColors.onAmber,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr('Level {level} · {label} · {n} questions', {
                        'level': level,
                        'label': tr(label),
                        'n': goal,
                      }),
                      style: AppTextStyles.cardBody.copyWith(
                        color: AppColors.onAmber,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.onAmber,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- ⚡ Speed round ----------

class _SpeedRoundCard extends StatelessWidget {
  const _SpeedRoundCard({required this.best, required this.onTap});

  final int best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.inkSurface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  shape: BoxShape.circle,
                ),
                child: const Text('⚡', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Speed round'),
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.white,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      best > 0
                          ? tr('60 seconds · your best: {n}', {'n': best})
                          : tr('60 seconds · as many as you can'),
                      style: AppTextStyles.cardBody.copyWith(
                        color: AppColors.white.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.amber,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 🎮 Play tiles ----------

/// A small square game tile in the PLAY section (2 per row).
class _PlayTile extends StatelessWidget {
  const _PlayTile({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.colour,
    this.textColour = AppColors.white,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color colour;
  final Color textColour;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colour,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: SizedBox(
          height: 128,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.card.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 21)),
                ),
                const Spacer(),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: textColour,
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardBody.copyWith(
                    color: textColour.withValues(alpha: 0.8),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------- 📅 On this day ----------

class _OnThisDayCard extends StatelessWidget {
  const _OnThisDayCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final found = historyFor(indiaToday());
    final e = found.event;
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: AppColors.cardBorder, width: 1.2),
      ),
      child: InkWell(
        key: const Key('on-this-day-card'),
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${found.isToday ? tr('📅 ON THIS DAY') : tr('📅 COMING UP')} · '
                '${dayAndMonth(e.month, e.day)}',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.indigo,
                  fontSize: 12.5,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                e.text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 15.5,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  tr('Guess the year →'),
                  style: AppTextStyles.link.copyWith(fontSize: 14.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 📖 Stories ----------

/// A row of round story circles, like on social apps. Unwatched stories
/// come first, with a coloured ring; watched ones get a grey ring.
class _StoriesRow extends StatelessWidget {
  const _StoriesRow({required this.seen, required this.onOpen});

  final Set<String> seen;
  final ValueChanged<ChatStory> onOpen;

  @override
  Widget build(BuildContext context) {
    // Each story read to the end brings one new story (unlockedStories).
    final unlocked = unlockedStories(seen);
    final ordered = [
      ...unlocked.stories.where((s) => !seen.contains(s.id)),
      ...unlocked.stories.where((s) => seen.contains(s.id)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('📖 STORIES · YOU WERE THERE'),
          style: AppTextStyles.label.copyWith(
            color: AppColors.indigo,
            fontSize: 12,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 104,
          child: ListView.separated(
            key: const Key('stories-row'),
            scrollDirection: Axis.horizontal,
            itemCount: ordered.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final story = ordered[i];
              return _StoryCircle(
                story: story,
                seen: seen.contains(story.id),
                isNew:
                    !seen.contains(story.id) && unlocked.newest.contains(story),
                onTap: () => onOpen(story),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StoryCircle extends StatelessWidget {
  const _StoryCircle({
    required this.story,
    required this.seen,
    this.isNew = false,
    required this.onTap,
  });

  final ChatStory story;
  final bool seen;

  /// From a batch that just appeared: shows a small "NEW" tag.
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('story-${story.id}'),
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  width: 66,
                  height: 66,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: seen
                        ? null
                        : LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [AppColors.amber, AppColors.indigo],
                          ),
                    color: seen ? AppColors.cardBorder : null,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.card,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      story.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                if (isNew)
                  Positioned(
                    bottom: -4,
                    child: Container(
                      key: Key('story-new-${story.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.amber,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.white, width: 1.5),
                      ),
                      child: Text(
                        tr('NEW'),
                        style: AppTextStyles.label.copyWith(
                          color: AppColors.onAmber,
                          fontSize: 9.5,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              story.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMuted.copyWith(
                fontSize: 11,
                height: 1.2,
                color: seen ? AppColors.muted : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Boojho's "Did you know?" fact ----------

class _FunFactCard extends StatelessWidget {
  const _FunFactCard({
    required this.fact,
    required this.onListen,
    required this.onRead,
  });

  final FunFact fact;
  final VoidCallback onListen;
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.amberLight,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.amber.withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💡', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tr('DID YOU KNOW?'),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.ink,
                    fontSize: 12.5,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Material(
                color: AppColors.amber,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onListen,
                  child: Tooltip(
                    message: tr('Hear Boojho say it'),
                    child: SizedBox.square(
                      dimension: 36,
                      child: Icon(
                        Icons.volume_up_outlined,
                        color: AppColors.onAmber,
                        size: 19,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            fact.text,
            style: AppTextStyles.cardTitle.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('From {course}', {'course': fact.course.title}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardBody.copyWith(fontSize: 12.5),
                ),
              ),
              TextButton(
                onPressed: onRead,
                child: Text(
                  tr('Read the lesson →'),
                  style: AppTextStyles.link.copyWith(fontSize: 13.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------- Current affairs / Learn topics ----------

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 13),
        decoration: _cardDecoration(radius: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.indigo, size: 22),
            const SizedBox(height: 12),
            Text(
              title,
              style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTextStyles.cardBody.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- Browse topics ----------

class _Topic {
  const _Topic(this.name, this.picture, this.subtitle, this.boojhoLine);

  final String name;

  /// Drawn for JaKnow: `assets/topics/<picture>.png`.
  final String picture;

  /// Short line under the name, e.g. "Kings and empires".
  final String subtitle;

  /// What Boojho says when you tap this topic.
  final String boojhoLine;
}

const List<_Topic> _topics = [
  _Topic(
    'History',
    'history',
    'Kings and empires',
    'Let’s travel back in time.',
  ),
  _Topic(
    'Geography',
    'geography',
    'Mountains, rivers, maps',
    'Let’s explore the world.',
  ),
  _Topic(
    'Politics',
    'politics',
    'Constitution, Parliament',
    'Let’s see how our country is run.',
  ),
  _Topic(
    'Science',
    'science',
    'Space, inventions, ISRO',
    'Let’s find out how things work.',
  ),
  _Topic(
    'Economy',
    'economy',
    'Money, banks, budgets',
    'Let’s follow the money.',
  ),
  _Topic(
    'Sports',
    'sports',
    'Cricket, Olympics',
    'Let’s talk about champions.',
  ),
];

/// Topic cards with a picture, two in each row.
class _TopicChips extends StatelessWidget {
  const _TopicChips({required this.onTap});

  final ValueChanged<_Topic> onTap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < _topics.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 12));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _TopicCard(topic: _topics[i], onTap: onTap),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: i + 1 < _topics.length
                  ? _TopicCard(topic: _topics[i + 1], onTap: onTap)
                  : const SizedBox(),
            ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}

/// One topic: its picture on top, name and short line below.
class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.topic, required this.onTap});

  final _Topic topic;
  final ValueChanged<_Topic> onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(20));
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: AppColors.cardBorder, width: 1.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('topic-${topic.picture}'),
        onTap: () => onTap(topic),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 160 / 110,
              child: Image.asset(
                'assets/topics/${topic.picture}.png',
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(topic.name),
                    style: AppTextStyles.headingSmall.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr(topic.subtitle),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round button with the user's first initial (or a person icon).
class _ProfileButton extends StatelessWidget {
  const _ProfileButton({
    required this.initial,
    required this.onTap,
    this.avatar = '',
  });

  final String? initial;

  /// The chosen avatar's id: shown instead of the initial when set.
  final String avatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'My profile',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Ink(
          width: 41,
          height: 41,
          decoration: BoxDecoration(
            color: AppColors.card,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
          ),
          child: Center(
            child: isPhotoAvatar(avatar)
                ? ProfileAvatar(name: initial ?? '', avatar: avatar, size: 37)
                : avatarById(avatar) != null
                ? Text(
                    avatarById(avatar)!.emoji,
                    style: const TextStyle(fontSize: 21),
                  )
                : initial == null
                ? Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.indigo,
                    size: 22,
                  )
                : Text(
                    initial!.toUpperCase(),
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.indigo,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// A slim indigo strip under the 🏆 card: everyday pahelis, any time.
/// The 📝 strip under the quiz card: "My mistakes · N to fix".
class _MistakesStrip extends StatelessWidget {
  const _MistakesStrip({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('mistakes-strip'),
      color: AppColors.amberLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.amber, width: 1.2),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 12, 11),
          child: Row(
            children: [
              const Text('📝', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: tr('My mistakes'),
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                      ),
                      TextSpan(
                        text:
                            '  ·  ${count == 1 ? tr('1 to fix') : tr('{n} to fix', {'n': '$count'})}',
                        style: AppTextStyles.cardBody.copyWith(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaheliStrip extends StatelessWidget {
  const _PaheliStrip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('paheli-strip'),
      color: AppColors.indigo,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 11, 12, 11),
          child: Row(
            children: [
              const Text('🧩', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: tr('More pahelis'),
                        style: AppTextStyles.cardTitle.copyWith(
                          color: AppColors.white,
                          fontSize: 15,
                        ),
                      ),
                      TextSpan(
                        text: '  ·  ${tr('Everyday riddles')}',
                        style: AppTextStyles.cardBody.copyWith(
                          color: AppColors.white.withValues(alpha: 0.75),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.amber),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 🏆 card: your place on this week's leaderboard.
class _LeaderboardCard extends StatelessWidget {
  const _LeaderboardCard({
    required this.league,
    required this.signedIn,
    required this.onTap,
  });

  /// Your league this week, or null (not signed in / offline).
  final League? league;
  final bool signedIn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final league = this.league;
    final mine = league?.rows.where((r) => r.isMe).firstOrNull;
    final leagueName = league == null
        ? null
        : tr('{league} League', {'league': tr(leagueNames[league.tier])});
    final subtitle = !signedIn
        ? tr('Sign up to compete with other learners')
        : mine == null || mine.xp == 0
        ? (leagueName == null
              ? tr('Finish today’s quiz to get on the board')
              : tr('{league} · earn XP to climb!', {'league': leagueName}))
        : tr('{league} · #{rank} · {xp} XP', {
            'league': leagueName ?? '',
            'rank': mine.rank,
            'xp': mine.xp,
          });
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Ink(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: _cardDecoration(radius: 22),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.amberLight,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: league == null
                  ? Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.amber,
                      size: 24,
                    )
                  : Text(
                      leagueEmojis[league.tier],
                      style: const TextStyle(fontSize: 22),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Leaderboard'),
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.cardBody.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
