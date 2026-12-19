import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/daily_quiz.dart';
import '../data/hindi/hindi_content.dart';
import '../data/library.dart';
import '../data/news_links.dart';
import '../services/lesson_finder.dart';
import '../services/library_service.dart';
import 'lesson_screen.dart';
import '../data/news_stories.dart';
import '../data/quiz_questions.dart';
import '../services/backend.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/boojho.dart';
import '../l10n/language.dart';

/// Current affairs: today's 10 stories (5 world, then 5 India), explained
/// simply by Boojho.
///
/// Without [stories], it loads the newest published stories from Supabase
/// (`news_items`), and shows the labelled samples until there are some.
///
/// Closes with the name of a bottom-bar tab (e.g. 'Quiz') when the user
/// taps one, so Home can open it.
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key, this.stories});

  final List<NewsStory>? stories;

  /// Stories a day in each section: 5 world + 5 India.
  static const perSection = 5;

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  final BoojhoVoice _voice = BoojhoVoice.instance;

  static const _tabs = ['Today', 'Yesterday', 'This week', 'Saved'];
  String _tab = 'Today';

  /// Stories opened so far.
  final Set<NewsStory> _read = {};

  /// The user's saved stories (🔖), newest first.
  List<NewsStory> _saved = [];

  /// Everything there is: the last 7 days of real news, or the samples.
  late List<NewsStory> _all = widget.stories ?? sampleStories;

  /// True while showing the built-in samples instead of real news.
  bool get _isSample => identical(_all, sampleStories);

  static bool _sameDay(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  /// A day's stories: world news first, then India news.
  List<NewsStory> _on(DateTime day) =>
      _worldFirst(_all.where((s) => _sameDay(s.date, day)));

  /// Today's stories: up to 5 world + up to 5 India. If none are published
  /// yet today, the newest day's instead (see [_todayIsOlder]). Samples have
  /// no date.
  List<NewsStory> get _today {
    if (_all.every((s) => s.date == null)) return _fiveEach(_all);
    final todays = _on(indiaToday());
    if (todays.isNotEmpty) return _fiveEach(todays);
    return _fiveEach(_on(_all.firstWhere((s) => s.date != null).date!));
  }

  static List<NewsStory> _fiveEach(List<NewsStory> stories) => [
    ...stories.where(isWorldNews).take(NewsScreen.perSection),
    ...stories.where((s) => !isWorldNews(s)).take(NewsScreen.perSection),
  ];

  /// The date of the stories shown under Today, when it isn't today.
  DateTime? get _todayIsOlder {
    final date = _today.first.date;
    return date == null || _sameDay(date, indiaToday()) ? null : date;
  }

  List<NewsStory> get _yesterday =>
      _on(indiaToday().subtract(const Duration(days: 1)));

  /// The stories the current tab shows.
  List<NewsStory> get _shown => switch (_tab) {
    'Today' => _today,
    'Yesterday' => _isSample ? const [] : _yesterday,
    'This week' => _isSample ? const [] : _all,
    'Saved' => _saved,
    _ => const [],
  };

  @override
  void initState() {
    super.initState();
    _load();
    _loadCourses();
  }

  /// The Library, to find the lessons behind each story (📚).
  List<Course> _courses = coursesInLanguage(builtInCourses);

  Future<void> _loadCourses() async {
    try {
      final courses = await LibraryService.instance.courses();
      if (mounted && courses.isNotEmpty) {
        setState(() {
          _courses = courses;
        });
      }
    } catch (_) {
      // Keep the built-in lessons.
    }
  }

  List<LessonMatch> _lessonsFor(NewsStory story) => lessonsForNews(
    headline: story.headline,
    summary: story.paragraphs.join(' '),
    category: story.category,
    courses: _courses,
  );

  Future<void> _openLesson(LessonMatch match) async {
    _voice.stop();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            LessonScreen(lessons: match.course.lessons, index: match.index),
      ),
    );
  }

  Future<void> _loadSaved() async {
    try {
      final saved = await Backend.instance.savedNews();
      if (mounted) setState(() => _saved = saved);
    } on BackendException catch (e) {
      debugPrint('JaKnow: could not load saved news (${e.message}).');
    }
  }

  bool _isSaved(NewsStory story) =>
      story.id != null && _saved.any((s) => s.id == story.id);

  /// 🔖: saves or un-saves [story]. Returns whether it is saved now.
  Future<bool> _toggleSave(NewsStory story) async {
    final id = story.id;
    final wasSaved = _isSaved(story);
    if (id == null) return wasSaved;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await Backend.instance.setNewsSaved(id, !wasSaved);
      if (mounted) {
        setState(() {
          _saved = wasSaved
              ? _saved.where((s) => s.id != id).toList()
              : [story, ..._saved];
        });
      }
      return !wasSaved;
    } on BackendException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return wasSaved;
    }
  }

  Future<void> _load() async {
    _loadSaved();
    if (widget.stories == null) {
      final real = await Backend.instance.fetchNews();
      if (!mounted) return;
      if (real != null && real.isNotEmpty) {
        setState(() {
          _all = real;
          _read.clear();
        });
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _voice.say(
        _todayIsOlder == null
            ? tr(
                'Here are today’s {n} stories. Tap one to read it, or tap '
                'the speaker and I’ll read the headlines.',
                {'n': _today.length},
              )
            : tr(
                'Here are the latest {n} stories. Tap one to read it, or tap '
                'the speaker and I’ll read the headlines.',
                {'n': _today.length},
              ),
      );
    });
  }

  @override
  void dispose() {
    _voice.stop();
    _clock.dispose();
    super.dispose();
  }

  /// Speaker button: read the tab's headlines, or stop if already talking.
  void _readHeadlines() {
    if (_voice.isSpeaking.value) {
      _voice.stop();
      return;
    }
    final stories = _shown;
    if (stories.isEmpty) return;
    _voice.setMuted(false);
    final lines = [
      for (var i = 0; i < stories.length; i++)
        '${tr('Story {n}, {category}.', {'n': i + 1, 'category': tr(stories[i].category)})} ${stories[i].headline}.',
    ];
    _voice.say(lines.join(' '));
  }

  Future<void> _openStory(NewsStory story) async {
    setState(() => _read.add(story));
    _voice.stop();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _StorySheet(
        story: story,
        animation: _clock,
        saved: _isSaved(story),
        // Saving needs a real story and an account.
        onSave: story.id == null || Backend.instance.currentProfile == null
            ? null
            : () => _toggleSave(story),
        onQuiz: story.quiz == null
            ? null
            : () {
                Navigator.of(context).pop(); // close the story first
                _quizMe(story);
              },
        lessons: _lessonsFor(story),
        onLesson: (match) {
          Navigator.of(context).pop(); // close the story first
          _openLesson(match);
        },
      ),
    );
    _voice.stop();
  }

  Future<void> _quizMe(NewsStory story) async {
    final question = story.quiz;
    if (question == null) return;
    _voice.stop();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _StoryQuizSheet(question: question),
    );
    _voice.stop();
  }

  void _onTab(String label) {
    if (label == 'Home') {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pop(label); // Home opens that tab
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: AppBottomBar(selected: 'News', onTap: _onTab),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tr('Current affairs'),
                    style: AppTextStyles.display.copyWith(fontSize: 30),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: _voice.isSpeaking,
                  builder: (context, speaking, _) => _SpeakerButton(
                    speaking: speaking,
                    onPressed: _readHeadlines,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _Tabs(
              tabs: _tabs,
              selected: _tab,
              onSelect: (tab) => setState(() => _tab = tab),
            ),
            const SizedBox(height: 18),
            ...switch (_tab) {
              'Today' => _todayTab(),
              'Yesterday' => _yesterdayTab(),
              'This week' => _weekTab(),
              _ => _savedTab(),
            },
          ],
        ),
      ),
    );
  }

  List<Widget> _todayTab() {
    final stories = _today;
    final worldCount = stories.where(isWorldNews).length;
    final older = _todayIsOlder;
    return [
      _ReadProgress(
        read: stories.where(_read.contains).length,
        total: stories.length,
      ),
      const SizedBox(height: 16),
      if (_isSample) ...[
        const _SampleNote(),
        const SizedBox(height: 12),
      ] else if (older != null) ...[
        _Note(
          tr(
            'Today’s stories aren’t ready yet. Here are the latest, from '
            '{day}.',
            {'day': _dayLabel(older)},
          ),
        ),
        const SizedBox(height: 12),
      ],
      _SectionHeading(
        key: Key(worldCount > 0 ? 'news-world' : 'news-india'),
        title: worldCount > 0 ? tr('🌍 WORLD NEWS') : tr('🇮🇳 INDIA NEWS'),
      ),
      const SizedBox(height: 10),
      ValueListenableBuilder<bool>(
        valueListenable: _voice.isSpeaking,
        builder: (context, speaking, _) => _TopStoryCard(
          story: stories.first,
          animation: _clock,
          isSpeaking: speaking,
          onRead: () => _openStory(stories.first),
          onQuiz: stories.first.quiz == null
              ? null
              : () => _quizMe(stories.first),
        ),
      ),
      const SizedBox(height: 12),
      for (var i = 1; i < stories.length; i++) ...[
        if (i == worldCount && worldCount > 0) ...[
          const SizedBox(height: 10),
          _SectionHeading(
            key: const Key('news-india'),
            title: tr('🇮🇳 INDIA NEWS'),
          ),
          const SizedBox(height: 10),
        ],
        _StoryRow(
          number: i + 1,
          story: stories[i],
          read: _read.contains(stories[i]),
          onTap: () => _openStory(stories[i]),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }

  /// Numbered rows, as for stories 2 to 10 on Today.
  List<Widget> _rows(List<NewsStory> stories) => [
    for (var i = 0; i < stories.length; i++) ...[
      _StoryRow(
        number: i + 1,
        story: stories[i],
        read: _read.contains(stories[i]),
        onTap: () => _openStory(stories[i]),
      ),
      const SizedBox(height: 10),
    ],
  ];

  List<Widget> _yesterdayTab() {
    if (_isSample) return [_EmptyTab(tab: _tab, animation: _clock)];
    final stories = _yesterday;
    if (stories.isEmpty) {
      return [
        _EmptyTab(
          tab: _tab,
          animation: _clock,
          message: tr(
            'No stories were picked for yesterday. Have a look at '
            'This week.',
          ),
        ),
      ];
    }
    return _rows(stories);
  }

  List<Widget> _savedTab() {
    if (Backend.instance.currentProfile == null) {
      return [
        _EmptyTab(
          tab: _tab,
          animation: _clock,
          message: tr('Sign up or log in to save stories and find them here.'),
        ),
      ];
    }
    if (_saved.isEmpty) return [_EmptyTab(tab: _tab, animation: _clock)];
    return _rows(_saved);
  }

  /// The last 7 days, one heading per day.
  List<Widget> _weekTab() {
    if (_isSample) return [_EmptyTab(tab: _tab, animation: _clock)];
    final days = <DateTime>[];
    for (final s in _all) {
      final d = s.date;
      if (d != null && !days.any((day) => _sameDay(d, day))) days.add(d);
    }
    final today = indiaToday();
    final yesterday = today.subtract(const Duration(days: 1));
    return [
      for (final day in days) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            _sameDay(day, today)
                ? tr('Today')
                : _sameDay(day, yesterday)
                ? '${tr('Yesterday')} · ${_dayLabel(day)}'
                : _dayLabel(day),
            style: AppTextStyles.cardTitle.copyWith(fontSize: 17),
          ),
        ),
        ..._rows(_on(day)),
        const SizedBox(height: 8),
      ],
    ];
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// e.g. "20 Nov".
String _dayLabel(DateTime d) => '${d.day} ${tr(_months[d.month - 1])}';

// ---------- Top: speaker, tabs, progress ----------

class _SpeakerButton extends StatelessWidget {
  const _SpeakerButton({required this.speaking, required this.onPressed});

  final bool speaking;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: Border.all(color: AppColors.line, width: 1.2),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 22,
        color: AppColors.indigo,
        tooltip: speaking ? tr('Stop Boojho') : tr('Hear the headlines'),
        icon: Icon(speaking ? Icons.stop_rounded : Icons.volume_up_outlined),
        onPressed: onPressed,
      ),
    );
  }
}

/// Today / Yesterday / This week / Saved, scrolling sideways.
class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<String> tabs;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, i) {
          final tab = tabs[i];
          final on = tab == selected;
          return InkWell(
            onTap: () => onSelect(tab),
            customBorder: const StadiumBorder(),
            child: Ink(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: ShapeDecoration(
                color: on ? AppColors.ink : AppColors.white,
                shape: StadiumBorder(
                  side: on
                      ? BorderSide.none
                      : const BorderSide(color: AppColors.line, width: 1.2),
                ),
              ),
              child: Center(
                child: Text(
                  tr(tab),
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 15,
                    fontWeight: on ? FontWeight.w800 : FontWeight.w700,
                    color: on ? AppColors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReadProgress extends StatelessWidget {
  const _ReadProgress({required this.read, required this.total});

  final int read;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: read / total),
              duration: const Duration(milliseconds: 350),
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: AppColors.indigo,
                backgroundColor: AppColors.track,
              ),
            ),
          ),
        ),
        const SizedBox(width: 18),
        Text(
          tr('{n} of {total} read', {'n': read, 'total': total}),
          style: AppTextStyles.subtitle.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

// ---------- Stories ----------

/// World news (the server's 'World' area); everything else is India news.
bool isWorldNews(NewsStory story) => story.category == 'World';

/// World stories first, then India, keeping the order inside each.
List<NewsStory> _worldFirst(Iterable<NewsStory> stories) => [
  ...stories.where(isWorldNews),
  ...stories.where((s) => !isWorldNews(s)),
];

/// "🌍 WORLD NEWS" / "🇮🇳 INDIA NEWS" above each half of Today.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: AppTextStyles.label.copyWith(
            color: AppColors.indigo,
            fontSize: 14,
            letterSpacing: 1.3,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(child: Divider(color: AppColors.cardBorder)),
      ],
    );
  }
}

/// Small rounded category label, e.g. "Science".
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.label, required this.amber});

  final String label;
  final bool amber;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
      decoration: ShapeDecoration(
        color: amber ? AppColors.amber : AppColors.cream,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        style: AppTextStyles.cardTitle.copyWith(
          fontSize: amber ? 13 : 12.5,
          fontWeight: amber ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
    );
  }
}

/// The big dark card for the top story.
class _TopStoryCard extends StatelessWidget {
  const _TopStoryCard({
    required this.story,
    required this.animation,
    required this.isSpeaking,
    required this.onRead,
    required this.onQuiz,
  });

  final NewsStory story;
  final Animation<double> animation;
  final bool isSpeaking;
  final VoidCallback onRead;

  /// Null when the story has no quiz: the button is hidden.
  final VoidCallback? onQuiz;

  @override
  Widget build(BuildContext context) {
    final white = AppColors.white;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CategoryChip(label: tr(story.category), amber: true),
              const Spacer(),
              Text(
                story.source ?? tr('{n} min read', {'n': story.minutes}),
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 13,
                  color: white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            story.headline,
            style: AppTextStyles.display.copyWith(
              fontSize: 22,
              color: white,
              height: 1.15,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              BoojhoAvatar(
                animation: animation,
                isSpeaking: isSpeaking,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      if (story.simpleWords != null)
                        TextSpan(
                          text: '${tr('In simple words:')} ',
                          style: TextStyle(
                            color: AppColors.amber,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      TextSpan(text: story.teaser),
                    ],
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.speech.copyWith(
                    color: white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CardButton(
                  label: tr('Read story'),
                  filled: true,
                  onPressed: onRead,
                ),
              ),
              if (onQuiz case final quiz?) ...[
                const SizedBox(width: 9),
                Expanded(
                  child: _CardButton(
                    label: tr('Quiz me on this'),
                    filled: false,
                    onPressed: quiz,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Amber "Read story" or outlined "Quiz me on this", on the dark card.
class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final bool filled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: filled ? AppColors.amber : AppColors.ink,
          foregroundColor: filled ? AppColors.ink : AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: StadiumBorder(
            side: filled
                ? BorderSide.none
                : BorderSide(
                    color: AppColors.white.withValues(alpha: 0.6),
                    width: 1.2,
                  ),
          ),
          textStyle: AppTextStyles.button.copyWith(fontSize: 15),
        ),
        onPressed: onPressed,
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      ),
    );
  }
}

/// A white row for stories 2 to 5. Shows a ✓ once read.
class _StoryRow extends StatelessWidget {
  const _StoryRow({
    required this.number,
    required this.story,
    required this.read,
    required this.onTap,
  });

  final int number;
  final NewsStory story;
  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Ink(
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: read ? AppColors.amber : AppColors.cream,
              ),
              child: read
                  ? const Icon(
                      Icons.check_rounded,
                      color: AppColors.ink,
                      size: 20,
                    )
                  : Text(
                      '$number',
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.indigo,
                      ),
                    ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CategoryChip(label: story.category, amber: false),
                  const SizedBox(height: 5),
                  Text(
                    story.headline,
                    style: AppTextStyles.cardTitle.copyWith(
                      fontSize: 15.5,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.muted,
              size: 26,
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown for Yesterday / This week / Saved until there's a news server.
class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.tab, required this.animation, this.message});

  final String tab;
  final Animation<double> animation;

  /// Overrides the usual message.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final message =
        this.message ??
        (tab == 'Saved'
            ? tr(
                'Stories you save will show up here. Open a story and tap 🔖 '
                'to save it.',
              )
            : tr(
                'Stories from {tab} will show up here once JaKnow gets its '
                'daily news.',
                {'tab': tr(tab).toLowerCase()},
              ));
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          BoojhoAvatar(animation: animation, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.speech.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Reading a story ----------

class _StorySheet extends StatelessWidget {
  const _StorySheet({
    required this.story,
    required this.animation,
    required this.onQuiz,
    this.saved = false,
    this.onSave,
    this.lessons = const [],
    this.onLesson,
  });

  /// 📚 The lessons that explain this story (may be empty).
  final List<LessonMatch> lessons;
  final ValueChanged<LessonMatch>? onLesson;

  final NewsStory story;
  final Animation<double> animation;

  /// Null when the story has no quiz: the button is hidden.
  final VoidCallback? onQuiz;

  /// Whether the story is saved when the sheet opens.
  final bool saved;

  /// 🔖: saves or un-saves; gives back whether it is saved now. Null for
  /// stories that can't be saved (the samples): the button is hidden.
  final Future<bool> Function()? onSave;

  @override
  Widget build(BuildContext context) {
    final voice = BoojhoVoice.instance;
    final simpleWords = story.simpleWords;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
        children: [
          const _SheetHandle(),
          const SizedBox(height: 16),
          Row(
            children: [
              _CategoryChip(label: tr(story.category), amber: true),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _sourceLine(story),
                  style: AppTextStyles.subtitle.copyWith(fontSize: 13),
                ),
              ),
              if (onSave case final save?)
                _SaveButton(saved: saved, onSave: save),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            story.headline,
            style: AppTextStyles.display.copyWith(fontSize: 26, height: 1.15),
          ),
          const SizedBox(height: 16),
          // Boojho's simple explanation, in a white box.
          if (simpleWords != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  ValueListenableBuilder<bool>(
                    valueListenable: voice.isSpeaking,
                    builder: (context, speaking, _) => BoojhoAvatar(
                      animation: animation,
                      isSpeaking: speaking,
                      size: 40,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${tr('In simple words:')} ',
                            style: TextStyle(
                              color: AppColors.indigo,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextSpan(text: simpleWords),
                        ],
                      ),
                      style: AppTextStyles.speech.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (simpleWords != null) const SizedBox(height: 16),
          for (final paragraph in story.paragraphs) ...[
            Text(
              paragraph,
              style: AppTextStyles.body.copyWith(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 12),
          ],
          if (story.url case final url?) ...[
            _FullStoryLink(source: story.source, url: url),
            const SizedBox(height: 12),
          ],
          if (lessons.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              tr('📚 LEARN THE BACKGROUND'),
              style: AppTextStyles.label.copyWith(
                color: AppColors.indigo,
                fontSize: 12,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < lessons.length; i++) ...[
              _LessonLink(
                key: Key('news-lesson-$i'),
                match: lessons[i],
                onTap: () => onLesson?.call(lessons[i]),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SheetButton(
                  label: tr('Listen'),
                  icon: Icons.volume_up_outlined,
                  dark: false,
                  onPressed: () {
                    voice.setMuted(false);
                    voice.say(
                      '${story.headline}. ${story.paragraphs.join(' ')}',
                    );
                  },
                ),
              ),
              if (onQuiz case final quiz?) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: _SheetButton(
                    label: tr('Quiz me'),
                    icon: Icons.help_outline_rounded,
                    dark: true,
                    onPressed: quiz,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// 📚 A lesson that explains the story: its title and course.
class _LessonLink extends StatelessWidget {
  const _LessonLink({super.key, required this.match, required this.onTap});

  final LessonMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.cardBorder, width: 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.indigo.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('📖', style: TextStyle(fontSize: 19)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      match.lesson.title,
                      style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      match.course.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMuted.copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.indigo),
            ],
          ),
        ),
      ),
    );
  }
}

/// "1 min read" for samples; "PIB · 20 Nov 2026" for real stories.
String _sourceLine(NewsStory story) {
  final source = story.source;
  if (source == null) return tr('{n} min read', {'n': story.minutes});
  final date = story.date;
  if (date == null) return source;
  return '$source · ${_dayLabel(date)} ${date.year}';
}

/// 🔖 in the story sheet. Keeps its own on/off look while the sheet is open.
class _SaveButton extends StatefulWidget {
  const _SaveButton({required this.saved, required this.onSave});

  final bool saved;
  final Future<bool> Function() onSave;

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  late bool _saved = widget.saved;
  bool _busy = false;

  Future<void> _tap() async {
    if (_busy) return;
    setState(() => _busy = true);
    final now = await widget.onSave();
    if (mounted) {
      setState(() {
        _saved = now;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: _saved ? tr('Remove from Saved') : tr('Save story'),
      color: AppColors.indigo,
      onPressed: _tap,
      icon: Icon(
        _saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        size: 26,
      ),
    );
  }
}

/// "Read full story on PIB ↗": opens the original article in the browser.
class _FullStoryLink extends StatelessWidget {
  const _FullStoryLink({required this.source, required this.url});

  final String? source;
  final String url;

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(url);
    // Only open normal web links.
    final ok =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(tr('Couldn’t open the story. Try again later.')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.indigo,
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.indigo, width: 1.4),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.button.copyWith(fontSize: 15.5),
        ),
        onPressed: () => _open(context),
        icon: const Icon(Icons.open_in_new_rounded, size: 19),
        label: Text(
          source == null
              ? tr('Read full story')
              : tr('Read full story on {source}', {'source': source!}),
        ),
      ),
    );
  }
}

/// Says clearly that the stories shown are samples, not today's news.
class _SampleNote extends StatelessWidget {
  const _SampleNote();

  @override
  Widget build(BuildContext context) => _Note(
    tr(
      'Sample stories from 2023–24. Real daily news will show here once '
      'it’s approved.',
    ),
  );
}

/// A small amber note above the stories.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.amber.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.ink,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.subtitle.copyWith(fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 5,
        decoration: BoxDecoration(
          color: AppColors.line,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.icon,
    required this.dark,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool dark;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: dark ? AppColors.ink : AppColors.white,
          foregroundColor: dark ? AppColors.white : AppColors.ink,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: StadiumBorder(
            side: dark
                ? BorderSide.none
                : const BorderSide(color: AppColors.line, width: 1.2),
          ),
          textStyle: AppTextStyles.button.copyWith(fontSize: 16),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
      ),
    );
  }
}

// ---------- "Quiz me on this": one quick question ----------

class _StoryQuizSheet extends StatefulWidget {
  const _StoryQuizSheet({required this.question});

  final QuizQuestion question;

  @override
  State<_StoryQuizSheet> createState() => _StoryQuizSheetState();
}

class _StoryQuizSheetState extends State<_StoryQuizSheet> {
  final BoojhoVoice _voice = BoojhoVoice.instance;
  int? _picked;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _voice.say(widget.question.question),
    );
  }

  void _pick(int i) {
    if (_picked != null) return;
    setState(() => _picked = i);
    final q = widget.question;
    final verdict = i == q.correctIndex
        ? tr('Correct!')
        : tr('Not quite. The answer is {answer}.', {'answer': q.correctAnswer});
    _voice.say('$verdict ${q.explanation}');
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final answered = _picked != null;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),
            const SizedBox(height: 16),
            Text(
              tr('QUICK QUESTION'),
              style: AppTextStyles.label.copyWith(letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Text(
              q.question,
              style: AppTextStyles.display.copyWith(fontSize: 22, height: 1.2),
            ),
            const SizedBox(height: 14),
            for (var i = 0; i < q.options.length; i++) ...[
              _QuickOption(
                text: q.options[i],
                state: !answered
                    ? null
                    : i == q.correctIndex
                    ? true
                    : i == _picked
                    ? false
                    : null,
                onTap: () => _pick(i),
              ),
              const SizedBox(height: 9),
            ],
            if (answered) ...[
              const SizedBox(height: 4),
              Text(
                q.explanation,
                style: AppTextStyles.subtitle.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    textStyle: AppTextStyles.button.copyWith(fontSize: 16),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(tr('Done')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One answer in the quick question. [state]: null = not marked,
/// true = the right answer, false = the wrong one that was picked.
class _QuickOption extends StatelessWidget {
  const _QuickOption({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;
  final bool? state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border) = switch (state) {
      true => (AppColors.successLight, AppColors.success),
      false => (AppColors.errorLight, AppColors.error),
      null => (AppColors.white, AppColors.line),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: state == null ? 1.2 : 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.fieldText.copyWith(
                  fontWeight: state == null ? FontWeight.w600 : FontWeight.w800,
                ),
              ),
            ),
            if (state != null)
              Icon(
                state! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: border,
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
