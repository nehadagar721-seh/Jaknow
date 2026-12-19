import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/daily_quiz.dart';
import '../data/pahelis.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho.dart';
import '../widgets/confetti_burst.dart';

/// Paheli time, saved on this phone: the paheli streak (days in a row with
/// pahelis played) and whether Paheli time already popped up today.
class PaheliDays {
  PaheliDays._();

  static const _streakKey = 'paheli_streak';
  static const _playedKey = 'paheli_played_day';
  static const _shownKey = 'paheli_shown_day';

  /// Kept here too, in case the phone can't save (e.g. in tests).
  static int _streak = 0;
  static String _played = '';
  static String _shown = '';

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _streak = prefs.getInt(_streakKey) ?? _streak;
      _played = prefs.getString(_playedKey) ?? _played;
      _shown = prefs.getString(_shownKey) ?? _shown;
    } catch (_) {}
  }

  /// Forget everything (tests).
  static void reset() {
    _streak = 0;
    _played = '';
    _shown = '';
  }

  /// The streak now: 0 if the last pahelis were before yesterday.
  static Future<int> streak([DateTime? today]) async {
    await _load();
    final day = today ?? indiaToday();
    final yesterday = dayKey(day.subtract(const Duration(days: 1)));
    if (_played == dayKey(day) || _played == yesterday) return _streak;
    return 0;
  }

  /// Today's pahelis are done: the streak grows by one (once a day).
  static Future<int> playedToday([DateTime? today]) async {
    await _load();
    final day = today ?? indiaToday();
    final key = dayKey(day);
    if (_played != key) {
      final yesterday = dayKey(day.subtract(const Duration(days: 1)));
      _streak = _played == yesterday ? _streak + 1 : 1;
      _played = key;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_streakKey, _streak);
        await prefs.setString(_playedKey, _played);
      } catch (_) {}
    }
    return _streak;
  }

  /// True only the first time it's asked each day: Paheli time pops up
  /// after the first daily quiz of the day, not after every practice quiz.
  static Future<bool> showToday([DateTime? today]) async {
    await _load();
    final key = dayKey(today ?? indiaToday());
    if (_shown == key) return false;
    _shown = key;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_shownKey, key);
    } catch (_) {}
    return true;
  }
}

enum _Stage { intro, playing, summary }

/// 🧩 Paheli time: pops up after the daily quiz. 3 GK pahelis first, then
/// "7 more pahelis" about everyday things. Practice only: no XP.
class PaheliScreen extends StatefulWidget {
  const PaheliScreen({super.key, this.gk, this.more}) : anyTime = false;

  /// From Home's 🧩 strip, any time: straight into 7 everyday pahelis,
  /// and "7 more pahelis" keeps giving new ones (no streak, no intro).
  const PaheliScreen.anyTime({super.key, this.more})
    : gk = null,
      anyTime = true;

  final bool anyTime;

  /// The pahelis to play (tests pass their own); otherwise today's.
  final List<Paheli>? gk;
  final List<Paheli>? more;

  @override
  State<PaheliScreen> createState() => _PaheliScreenState();
}

class _PaheliScreenState extends State<PaheliScreen>
    with SingleTickerProviderStateMixin {
  final _voice = BoojhoVoice.instance;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  late final List<Paheli> _gk = widget.gk ?? gkPahelisFor();
  late final List<Paheli> _more =
      widget.more ?? (widget.anyTime ? _nextBatch() : morePahelisFor());

  /// Everyday pahelis already played on this screen (any-time mode).
  final Set<String> _played = {};

  /// A new batch of everyday pahelis, none played yet on this screen.
  List<Paheli> _nextBatch() {
    final batch = randomEverydayPahelis(exclude: _played);
    _played.addAll(batch.map((p) => p.id));
    return batch;
  }

  _Stage _stage = _Stage.intro;
  bool _playingMore = false;
  bool _moreDone = false;
  List<Paheli> _set = [];
  int _index = 0;
  bool _hint = false;
  List<String> _choices = [];
  String? _picked;
  int _score = 0;
  int _right = 0;
  int _celebrate = 0;
  int _streak = 0;

  Paheli get _paheli => _set[_index];
  PaheliText get _text => _paheli.text;
  bool get _answered => _picked != null;
  bool get _gotIt => _picked == _text.answer;

  @override
  void initState() {
    super.initState();
    PaheliDays.streak().then((s) {
      if (mounted) setState(() => _streak = s);
    });
    if (widget.anyTime) {
      _played.addAll(_more.map((p) => p.id));
      _start(_more, more: true);
      _voice.say(tr('बूझो तो जानें! Here are some everyday pahelis.'));
      return;
    }
    _voice.say(tr('Paheli time! Let’s see if you can guess these.'));
  }

  @override
  void dispose() {
    _voice.stop();
    _clock.dispose();
    super.dispose();
  }

  void _start(List<Paheli> set, {required bool more}) {
    _voice.stop();
    setState(() {
      _set = set;
      _playingMore = more;
      _index = 0;
      _score = 0;
      _right = 0;
      _stage = _Stage.playing;
      _setUp();
    });
  }

  void _setUp() {
    _hint = false;
    _picked = null;
    _choices = [_text.answer, ..._text.wrong]..shuffle();
  }

  void _showHint() {
    if (_answered || _hint) return;
    HapticFeedback.selectionClick();
    setState(() => _hint = true);
  }

  void _pick(String choice) {
    if (_answered) return;
    final right = choice == _text.answer;
    setState(() {
      _picked = choice;
      if (right) {
        _score += paheliPoints(right: true, usedHint: _hint);
        _right++;
        _celebrate++;
      }
    });
    right ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact();
    _voice.say(_boojhoLine());
  }

  String _boojhoLine() {
    final t = _text;
    final first = _gotIt
        ? tr('Boojh liya! 🎉 It’s {answer}.', {'answer': t.answer})
        : tr('Almost! The answer is {answer}.', {'answer': t.answer});
    return '$first ${t.fact}';
  }

  Future<void> _next() async {
    if (_index + 1 < _set.length) {
      _voice.stop();
      setState(() {
        _index++;
        _setUp();
      });
      return;
    }
    // A set is finished.
    if (!_playingMore) {
      final streak = await PaheliDays.playedToday();
      if (!mounted) return;
      _streak = streak;
    } else {
      _moreDone = true;
    }
    setState(() => _stage = _Stage.summary);
    HapticFeedback.heavyImpact();
    _voice.say(_summaryLine());
  }

  String _summaryLine() => tr('You guessed {n} of {total}! {points} points.', {
    'n': _right,
    'total': _set.length,
    'points': _score,
  });

  void _speakRiddle() => _voice.sayNow(_text.riddle.replaceAll('\n', ' '));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _stage == _Stage.intro
          ? AppColors.indigo
          : AppColors.creamLight,
      body: SafeArea(
        child: switch (_stage) {
          _Stage.intro => _intro(),
          _Stage.playing => _playing(),
          _Stage.summary => _summary(),
        },
      ),
    );
  }

  // ---------- The pop-up ----------

  Widget _intro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ValueListenableBuilder<bool>(
                      valueListenable: _voice.isSpeaking,
                      builder: (context, speaking, _) => BoojhoAvatar(
                        animation: _clock,
                        isSpeaking: speaking,
                        size: 130,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      tr('🧩 Paheli time!'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.display.copyWith(
                        color: AppColors.white,
                        fontSize: 36,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'पहेली का समय!',
                      style: AppTextStyles.display.copyWith(
                        color: AppColors.amber,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      tr(
                        'Great quiz! Now {n} quick riddles from Boojho. '
                        'Guess the answer, use a hint if you’re stuck.',
                        {'n': _gk.length},
                      ),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                        fontSize: 16,
                        height: 1.45,
                      ),
                    ),
                    if (_streak > 0) ...[
                      const SizedBox(height: 16),
                      _StreakPill(days: _streak),
                    ],
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              key: const Key('paheli-start'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amber,
                foregroundColor: AppColors.ink,
                elevation: 0,
                shape: const StadiumBorder(),
                textStyle: AppTextStyles.button.copyWith(fontSize: 17),
              ),
              onPressed: () => _start(_gk, more: false),
              child: Text(tr('Let’s go!')),
            ),
          ),
          TextButton(
            key: const Key('paheli-skip'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              tr('Not now'),
              style: AppTextStyles.link.copyWith(
                color: AppColors.white,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- A paheli ----------

  Widget _playing() {
    final t = _text;
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  BackCircleButton(
                    icon: Icons.close_rounded,
                    tooltip: tr('Leave Paheli time'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Paheli {n} of {total}', {
                            'n': _index + 1,
                            'total': _set.length,
                          }),
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: (_index + (_answered ? 1 : 0)) / _set.length,
                            minHeight: 9,
                            color: AppColors.amber,
                            backgroundColor: AppColors.track,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.indigo,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '⭐ $_score',
                      key: const Key('paheli-score'),
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                children: [
                  _RiddleCard(
                    paheli: _paheli,
                    answered: _answered,
                    onSpeak: _speakRiddle,
                  ),
                  if (_hint || !_answered) ...[
                    const SizedBox(height: 10),
                    if (_hint)
                      Container(
                        key: const Key('paheli-hint-text'),
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        decoration: BoxDecoration(
                          color: AppColors.amberLight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '💡 ${t.hint}',
                          style: AppTextStyles.body.copyWith(fontSize: 14.5),
                        ),
                      )
                    else
                      SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          key: const Key('paheli-hint'),
                          onPressed: _showHint,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.indigo,
                            side: const BorderSide(
                              color: AppColors.indigo,
                              width: 1.4,
                            ),
                            shape: const StadiumBorder(),
                            textStyle: AppTextStyles.button.copyWith(
                              fontSize: 15,
                            ),
                          ),
                          child: Text(tr('💡 Show a hint (−10 points)')),
                        ),
                      ),
                  ],
                  const SizedBox(height: 14),
                  for (final choice in _choices) ...[
                    _Choice(
                      text: choice,
                      state: !_answered
                          ? _ChoiceState.normal
                          : choice == t.answer
                          ? _ChoiceState.right
                          : choice == _picked
                          ? _ChoiceState.wrong
                          : _ChoiceState.faded,
                      onTap: () => _pick(choice),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (_answered) ...[
                    const SizedBox(height: 4),
                    ValueListenableBuilder<bool>(
                      valueListenable: _voice.isSpeaking,
                      builder: (context, speaking, _) => _BoojhoBox(
                        clock: _clock,
                        speaking: speaking,
                        hop: _gotIt ? _celebrate : 0,
                        line: _boojhoLine(),
                        onTap: () => _voice.sayNow(_boojhoLine()),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        key: const Key('paheli-next'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.ink,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                          textStyle: AppTextStyles.button.copyWith(
                            fontSize: 17,
                          ),
                        ),
                        onPressed: _next,
                        child: Text(
                          _index + 1 < _set.length
                              ? tr('Next paheli')
                              : tr('See how I did'),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    tr('Right answer: 20 points, or 10 with the hint'),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.subtitle.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ],
        ),
        Positioned.fill(
          child: ConfettiBurst(
            trigger: _celebrate,
            pieces: 40,
            origin: const Alignment(0, -0.4),
          ),
        ),
      ],
    );
  }

  // ---------- After a set ----------

  Widget _summary() {
    final total = _set.length * paheliPoints(right: true, usedHint: false);
    final canMore = widget.anyTime || (!_playingMore && !_moreDone);
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 28),
                      Text(
                        _right == _set.length
                            ? tr('Paheli champion! 🏆')
                            : tr('Pahelis done!'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.display.copyWith(fontSize: 32),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: 150,
                        height: 150,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_score',
                              key: const Key('paheli-final-score'),
                              style: AppTextStyles.display.copyWith(
                                fontSize: 50,
                              ),
                            ),
                            Text(
                              tr('of {n} points', {'n': total}),
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.ink,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        tr('{n} of {total} guessed right', {
                          'n': _right,
                          'total': _set.length,
                        }),
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                      ),
                      if (_streak > 0) ...[
                        const SizedBox(height: 12),
                        _StreakPill(days: _streak, light: true),
                      ],
                      const SizedBox(height: 18),
                      ValueListenableBuilder<bool>(
                        valueListenable: _voice.isSpeaking,
                        builder: (context, speaking, _) => _BoojhoBox(
                          clock: _clock,
                          speaking: speaking,
                          hop: _right > 0 ? 1 : 0,
                          line: widget.anyTime
                              ? '${_summaryLine()} ${tr('Tap below for 7 new ones!')}'
                              : canMore
                              ? tr(
                                  'Want more? I have {n} pahelis about '
                                  'everyday things: home, food, nature…',
                                  {'n': _more.length},
                                )
                              : _summaryLine(),
                          onTap: () => _voice.sayNow(_summaryLine()),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr('Pahelis are for fun: no XP.'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subtitle.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ),
              if (canMore)
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    key: const Key('paheli-more'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.indigo,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                      textStyle: AppTextStyles.button.copyWith(fontSize: 17),
                    ),
                    onPressed: () => _start(
                      widget.anyTime ? _nextBatch() : _more,
                      more: true,
                    ),
                    child: Text(tr('🧩 {n} more pahelis', {'n': _more.length})),
                  ),
                ),
              TextButton(
                key: const Key('paheli-done'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  tr('Done'),
                  style: AppTextStyles.link.copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        if (_right == _set.length && _right > 0)
          const Positioned.fill(
            child: ConfettiBurst(
              trigger: 1,
              pieces: 90,
              origin: Alignment(0, -0.5),
              playOnStart: true,
            ),
          ),
      ],
    );
  }
}

// ---------- Small pieces ----------

/// "🔥 Paheli streak: N days".
class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.days, this.light = false});

  final int days;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('paheli-streak'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: light ? AppColors.amberLight : AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        days == 1
            ? tr('🔥 Paheli streak: 1 day')
            : tr('🔥 Paheli streak: {n} days', {'n': days}),
        style: AppTextStyles.label.copyWith(color: AppColors.ink, fontSize: 14),
      ),
    );
  }
}

/// The white card with the riddle: the Hindi rhyme, and in English mode
/// its English meaning under it. 🔊 = Boojho reads it.
class _RiddleCard extends StatelessWidget {
  const _RiddleCard({
    required this.paheli,
    required this.answered,
    required this.onSpeak,
  });

  final Paheli paheli;
  final bool answered;
  final VoidCallback onSpeak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 10, 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.amberLight,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  answered ? paheli.emoji : '🧩',
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'बूझो तो जानें!',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.indigo,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                key: const Key('paheli-speak'),
                tooltip: tr('Hear it'),
                onPressed: onSpeak,
                icon: const Icon(
                  Icons.volume_up_rounded,
                  color: AppColors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              paheli.hi.riddle,
              style: AppTextStyles.display.copyWith(
                fontSize: 19,
                height: 1.5,
                letterSpacing: 0,
              ),
            ),
          ),
          if (!Language.isHindi) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                paheli.en.riddle,
                key: const Key('paheli-english'),
                style: AppTextStyles.subtitle.copyWith(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _ChoiceState { normal, right, wrong, faded }

class _Choice extends StatelessWidget {
  const _Choice({required this.text, required this.state, required this.onTap});

  final String text;
  final _ChoiceState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border) = switch (state) {
      _ChoiceState.normal => (AppColors.white, AppColors.line),
      _ChoiceState.right => (AppColors.successLight, AppColors.success),
      _ChoiceState.wrong => (AppColors.errorLight, AppColors.error),
      _ChoiceState.faded => (AppColors.white, AppColors.cardBorder),
    };
    final tile = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border, width: 1.6),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 15.5,
                    color: state == _ChoiceState.faded
                        ? AppColors.muted
                        : AppColors.ink,
                  ),
                ),
              ),
              if (state == _ChoiceState.right)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                ),
              if (state == _ChoiceState.wrong)
                const Icon(Icons.cancel_rounded, color: AppColors.error),
            ],
          ),
        ),
      ),
    );
    return state == _ChoiceState.wrong ? ShakeOnce(child: tile) : tile;
  }
}

/// Boojho's face with what he says (tap to hear it again).
class _BoojhoBox extends StatelessWidget {
  const _BoojhoBox({
    required this.clock,
    required this.speaking,
    required this.hop,
    required this.line,
    required this.onTap,
  });

  final Animation<double> clock;
  final bool speaking;
  final int hop;
  final String line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.amberLight,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HappyHop(
              trigger: hop,
              child: BoojhoAvatar(
                animation: clock,
                isSpeaking: speaking,
                size: 44,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                line,
                style: AppTextStyles.speech.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
