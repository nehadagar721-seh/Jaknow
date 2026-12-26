import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quiz_mix.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho.dart';
import '../widgets/confetti_burst.dart';

/// The best Quiz mix score, saved on this phone.
class QuizMixBest {
  QuizMixBest._();

  static const _key = 'quiz_mix_best';
  static int _memory = 0;

  static Future<int> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _memory = math.max(_memory, prefs.getInt(_key) ?? 0);
    } catch (_) {}
    return _memory;
  }

  static Future<void> save(int best) async {
    _memory = math.max(_memory, best);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_key, _memory);
    } catch (_) {}
  }
}

/// 🎲 Quiz mix: true or false, put events in order, and match the pairs,
/// all in one round. Practice only: no XP and no streak.
class QuizMixScreen extends StatefulWidget {
  const QuizMixScreen({super.key, this.challenges});

  /// The round to play (tests pass their own); otherwise a random one.
  final List<MixChallenge>? challenges;

  @override
  State<QuizMixScreen> createState() => _QuizMixScreenState();
}

class _QuizMixScreenState extends State<QuizMixScreen>
    with SingleTickerProviderStateMixin {
  final _voice = BoojhoVoice.instance;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  late List<MixChallenge> _round;
  int _roundNumber = 0;
  int _index = 0;
  int _score = 0;

  /// Points from the challenge just finished (null while playing it).
  int? _lastPoints;
  int _celebrate = 0;
  bool _done = false;
  int _best = 0;
  bool _newBest = false;

  int get _maxPoints => _round.fold(0, (sum, c) => sum + c.maxPoints);

  @override
  void initState() {
    super.initState();
    QuizMixBest.load().then((best) {
      if (mounted) setState(() => _best = best);
    });
    _newRound();
  }

  @override
  void dispose() {
    _voice.stop();
    _clock.dispose();
    super.dispose();
  }

  void _newRound() {
    _round = widget.challenges ?? quizMixRound();
    _roundNumber++;
    _index = 0;
    _score = 0;
    _lastPoints = null;
    _done = false;
    _newBest = false;
  }

  void _finished(int points) {
    final challenge = _round[_index];
    setState(() {
      _lastPoints = points;
      _score += points;
      if (points > 0) _celebrate++;
    });
    points > 0 ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact();
    final tf = challenge.trueFalse;
    if (tf != null) {
      _voice.say(tf.explain);
    } else if (points == challenge.maxPoints) {
      _voice.say(tr('Perfect! Full marks!'));
    } else {
      _voice.say(
        tr('You got {n} points. Look at the right answers!', {'n': points}),
      );
    }
  }

  void _next() {
    _voice.stop();
    if (_index + 1 < _round.length) {
      setState(() {
        _index++;
        _lastPoints = null;
      });
      return;
    }
    final newBest = _score > _best;
    setState(() {
      _done = true;
      _newBest = newBest;
      if (newBest) _best = _score;
    });
    if (newBest) QuizMixBest.save(_score);
    HapticFeedback.heavyImpact();
    _voice.say(
      '${tr('You scored {n} points!', {'n': _score})} '
      '${newBest ? tr('That’s a new best!') : tr('Play again for a new mix!')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamLight,
      body: SafeArea(child: _done ? _results() : _playing()),
    );
  }

  // ---------- A challenge ----------

  Widget _playing() {
    final challenge = _round[_index];
    final key = ValueKey('$_roundNumber-$_index');
    final Widget body;
    final (String emoji, String kind) = switch (challenge) {
      MixChallenge(trueFalse: _?) => ('✅', tr('TRUE OR FALSE?')),
      MixChallenge(timeline: _?) => ('📅', tr('PUT IN ORDER')),
      _ => ('🔗', tr('MATCH THE PAIRS')),
    };
    if (challenge.trueFalse != null) {
      body = _TrueFalseView(
        key: key,
        question: challenge.trueFalse!,
        onDone: _finished,
      );
    } else if (challenge.timeline != null) {
      body = _TimelineView(
        key: key,
        set: challenge.timeline!,
        onDone: _finished,
      );
    } else {
      body = _MatchView(key: key, set: challenge.match!, onDone: _finished);
    }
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
                    tooltip: tr('Leave Quiz mix'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('{n} of {total}', {
                            'n': _index + 1,
                            'total': _round.length,
                          }),
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value:
                                (_index + (_lastPoints != null ? 1 : 0)) /
                                _round.length,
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
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  Text(
                    '$emoji  $kind',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.indigo,
                      fontSize: 14,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  body,
                  if (_lastPoints != null) ...[
                    const SizedBox(height: 14),
                    if (challenge.trueFalse == null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _voice.isSpeaking,
                          builder: (context, speaking, _) => _BoojhoLine(
                            clock: _clock,
                            speaking: speaking,
                            hop: _lastPoints! > 0 ? _celebrate : 0,
                            text: _lastPoints == challenge.maxPoints
                                ? tr('Perfect! Full marks!')
                                : tr(
                                    'You got {n} points. Look at the right answers!',
                                    {'n': _lastPoints!},
                                  ),
                          ),
                        ),
                      ),
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        key: const Key('mix-next'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.inkSurface,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: const StadiumBorder(),
                          textStyle: AppTextStyles.button.copyWith(
                            fontSize: 17,
                          ),
                        ),
                        onPressed: _next,
                        child: Text(
                          _index + 1 < _round.length
                              ? tr('Next')
                              : tr('See my score'),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        Positioned.fill(
          child: ConfettiBurst(
            trigger: _celebrate,
            pieces: 36,
            origin: const Alignment(0, -0.4),
          ),
        ),
      ],
    );
  }

  // ---------- The round's score ----------

  Widget _results() {
    final line = _newBest
        ? tr('A new best! You are on fire. 🔥')
        : tr('Well played! Your best is {n}. Can you beat it?', {'n': _best});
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
                        _newBest ? tr('New best! 🎉') : tr('Round complete!'),
                        style: AppTextStyles.display.copyWith(fontSize: 34),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: 150,
                        height: 150,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_score',
                              key: const Key('mix-final-score'),
                              style: AppTextStyles.display.copyWith(
                                fontSize: 54,
                              ),
                            ),
                            Text(
                              tr('of {n} points', {'n': _maxPoints}),
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.onAmber,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        tr('Your best: {n}', {'n': _best}),
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 18),
                      ValueListenableBuilder<bool>(
                        valueListenable: _voice.isSpeaking,
                        builder: (context, speaking, _) => _BoojhoLine(
                          clock: _clock,
                          speaking: speaking,
                          hop: _newBest ? 1 : 0,
                          text: line,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr('Quiz mix is practice: no XP, just fun.'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subtitle.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.inkSurface,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    textStyle: AppTextStyles.button.copyWith(fontSize: 17),
                  ),
                  onPressed: () {
                    _voice.stop();
                    setState(_newRound);
                  },
                  child: Text(tr('Play again')),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  tr('Done'),
                  style: AppTextStyles.link.copyWith(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
        if (_newBest)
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

// ---------- ✅ True or false ----------

class _TrueFalseView extends StatefulWidget {
  const _TrueFalseView({
    super.key,
    required this.question,
    required this.onDone,
  });

  final TrueFalse question;
  final ValueChanged<int> onDone;

  @override
  State<_TrueFalseView> createState() => _TrueFalseViewState();
}

class _TrueFalseViewState extends State<_TrueFalseView> {
  bool? _answer;

  void _pick(bool answer) {
    if (_answer != null) return;
    setState(() => _answer = answer);
    widget.onDone(answer == widget.question.isTrue ? trueFalsePoints : 0);
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final answered = _answer != null;
    final right = _answer == q.isTrue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.cardBorder, width: 1.2),
          ),
          child: Text(
            q.statement,
            style: AppTextStyles.display.copyWith(
              fontSize: 21,
              height: 1.25,
              letterSpacing: -0.4,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final value in [true, false]) ...[
              if (!value) const SizedBox(width: 12),
              Expanded(
                child: _BigChoice(
                  key: Key(value ? 'tf-true' : 'tf-false'),
                  label: value ? tr('✅ True') : tr('❌ False'),
                  state: !answered
                      ? _Look.normal
                      : value == q.isTrue
                      ? _Look.right
                      : value == _answer
                      ? _Look.wrong
                      : _Look.faded,
                  onTap: () => _pick(value),
                ),
              ),
            ],
          ],
        ),
        if (answered) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: right ? AppColors.successLight : AppColors.errorLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  right ? tr('Correct! +10') : tr('Not this time'),
                  style: AppTextStyles.cardTitle.copyWith(
                    color: right ? AppColors.success : AppColors.error,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  q.explain,
                  style: AppTextStyles.body.copyWith(fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ---------- 📅 Put in order ----------

class _TimelineView extends StatefulWidget {
  const _TimelineView({super.key, required this.set, required this.onDone});

  final TimelineSet set;
  final ValueChanged<int> onDone;

  @override
  State<_TimelineView> createState() => _TimelineViewState();
}

class _TimelineViewState extends State<_TimelineView> {
  /// The events' right positions (0 = oldest), in the order shown.
  late final List<int> _shown = _shuffled();

  /// Right positions of the events tapped so far, in tap order.
  final List<int> _tapped = [];
  bool _checked = false;

  List<int> _shuffled() {
    final n = widget.set.events.length;
    final order = List.generate(n, (i) => i);
    // Never show them already in the right order.
    do {
      order.shuffle();
    } while (n > 1 && List.generate(n, (i) => i).join() == order.join());
    return order;
  }

  void _tap(int event) {
    if (_checked) return;
    HapticFeedback.selectionClick();
    setState(() {
      final at = _tapped.indexOf(event);
      if (at >= 0) {
        // Tapping a numbered event takes it (and the ones after it) back.
        _tapped.removeRange(at, _tapped.length);
      } else {
        _tapped.add(event);
      }
    });
  }

  void _check() {
    var right = 0;
    for (var i = 0; i < _tapped.length; i++) {
      if (_tapped[i] == i) right++;
    }
    setState(() => _checked = true);
    widget.onDone(right * timelinePointsEach);
  }

  @override
  Widget build(BuildContext context) {
    final events = widget.set.events;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.set.title,
          style: AppTextStyles.display.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 4),
        Text(
          _checked
              ? tr('The years show the right order.')
              : tr('Tap the events from OLDEST to NEWEST.'),
          style: AppTextStyles.subtitle.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 12),
        for (final event in _shown) ...[
          _TimelineCard(
            key: Key('event-$event'),
            text: events[event].text,
            number: _tapped.contains(event) ? _tapped.indexOf(event) + 1 : null,
            year: _checked ? events[event].year : null,
            look: !_checked
                ? _Look.normal
                : _tapped.indexOf(event) == event
                ? _Look.right
                : _Look.wrong,
            onTap: () => _tap(event),
          ),
          const SizedBox(height: 10),
        ],
        if (!_checked)
          SizedBox(
            height: 52,
            child: ElevatedButton(
              key: const Key('timeline-check'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.indigo,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.track,
                disabledForegroundColor: AppColors.muted,
                elevation: 0,
                shape: const StadiumBorder(),
                textStyle: AppTextStyles.button.copyWith(fontSize: 16),
              ),
              onPressed: _tapped.length == events.length ? _check : null,
              child: Text(tr('Check my order')),
            ),
          ),
      ],
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    super.key,
    required this.text,
    required this.number,
    required this.year,
    required this.look,
    required this.onTap,
  });

  final String text;
  final int? number;
  final String? year;
  final _Look look;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border) = look.colours;
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: number != null && look == _Look.normal
              ? AppColors.indigo
              : border,
          width: 1.6,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: number != null ? AppColors.indigo : AppColors.track,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  number != null ? '$number' : '?',
                  style: AppTextStyles.label.copyWith(
                    color: number != null ? AppColors.white : AppColors.muted,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5),
                ),
              ),
              if (year != null) ...[
                const SizedBox(width: 8),
                Text(
                  year!,
                  style: AppTextStyles.cardTitle.copyWith(
                    fontSize: 14,
                    color: look == _Look.right
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- 🔗 Match the pairs ----------

class _MatchView extends StatefulWidget {
  const _MatchView({super.key, required this.set, required this.onDone});

  final MatchSet set;
  final ValueChanged<int> onDone;

  @override
  State<_MatchView> createState() => _MatchViewState();
}

class _MatchViewState extends State<_MatchView> {
  /// Pair numbers for the right column, shuffled.
  late final List<int> _rightOrder = [
    for (var i = 0; i < widget.set.pairs.length; i++) i,
  ]..shuffle();

  final Set<int> _matched = {};
  int? _selected;

  /// The right-column item that was just a wrong try (shown red).
  int? _wrong;
  int _mistakes = 0;
  bool _done = false;

  void _tapLeft(int pair) {
    if (_done || _matched.contains(pair)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selected = pair;
      _wrong = null;
    });
  }

  void _tapRight(int pair) {
    if (_done || _matched.contains(pair) || _selected == null) return;
    if (pair == _selected) {
      HapticFeedback.lightImpact();
      setState(() {
        _matched.add(pair);
        _selected = null;
        _wrong = null;
      });
      if (_matched.length == widget.set.pairs.length) {
        _done = true;
        widget.onDone(matchPoints(_mistakes));
      }
    } else {
      HapticFeedback.mediumImpact();
      setState(() {
        _wrong = pair;
        _mistakes++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pairs = widget.set.pairs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.set.title,
          style: AppTextStyles.display.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 4),
        Text(
          _done
              ? tr('All matched! Mistakes: {n}', {'n': _mistakes})
              : tr('Tap one on the left, then its partner on the right.'),
          style: AppTextStyles.subtitle.copyWith(fontSize: 14),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  for (var i = 0; i < pairs.length; i++) ...[
                    _MatchTile(
                      key: Key('left-$i'),
                      text: pairs[i].left,
                      look: _matched.contains(i)
                          ? _Look.right
                          : _selected == i
                          ? _Look.selected
                          : _Look.normal,
                      onTap: () => _tapLeft(i),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                children: [
                  for (final i in _rightOrder) ...[
                    _MatchTile(
                      key: Key('right-$i'),
                      text: pairs[i].right,
                      look: _matched.contains(i)
                          ? _Look.right
                          : _wrong == i
                          ? _Look.wrong
                          : _Look.normal,
                      onTap: () => _tapRight(i),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({
    super.key,
    required this.text,
    required this.look,
    required this.onTap,
  });

  final String text;
  final _Look look;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border) = look.colours;
    final tile = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: 1.6),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.cardTitle.copyWith(
              fontSize: 14.5,
              color: look == _Look.selected ? AppColors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
    return look == _Look.wrong
        ? ShakeOnce(key: UniqueKey(), child: tile)
        : tile;
  }
}

// ---------- Shared small pieces ----------

enum _Look {
  normal,
  selected,
  right,
  wrong,
  faded;

  (Color, Color) get colours => switch (this) {
    _Look.normal => (AppColors.card, AppColors.line),
    _Look.selected => (AppColors.indigo, AppColors.indigo),
    _Look.right => (AppColors.successLight, AppColors.success),
    _Look.wrong => (AppColors.errorLight, AppColors.error),
    _Look.faded => (AppColors.card, AppColors.cardBorder),
  };
}

class _BigChoice extends StatelessWidget {
  const _BigChoice({
    super.key,
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _Look state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border) = state.colours;
    final tile = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border, width: 1.8),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: SizedBox(
          height: 64,
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.cardTitle.copyWith(
                fontSize: 18,
                color: state == _Look.faded ? AppColors.muted : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
    return state == _Look.wrong ? ShakeOnce(child: tile) : tile;
  }
}

/// Boojho's face with a short line.
class _BoojhoLine extends StatelessWidget {
  const _BoojhoLine({
    required this.clock,
    required this.speaking,
    required this.hop,
    required this.text,
  });

  final Animation<double> clock;
  final bool speaking;
  final int hop;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.amberLight,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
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
              text,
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
