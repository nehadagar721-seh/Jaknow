import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/who_am_i.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho.dart';
import '../widgets/confetti_burst.dart';

/// The best "Who am I?" round score, saved on this phone.
class WhoAmIBest {
  WhoAmIBest._();

  static const _key = 'who_am_i_best';

  /// Kept here too, in case the phone can't save (e.g. in tests).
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

/// 🕵️ "Who am I?": guess the person, place or thing from clues that are
/// shown one at a time. Fewer clues = more points (40, 30, 20, 10).
/// Practice only: no XP and no streak.
class WhoAmIScreen extends StatefulWidget {
  const WhoAmIScreen({super.key, this.puzzles});

  /// The puzzles to play (tests pass their own); otherwise a random round.
  final List<WhoAmI>? puzzles;

  @override
  State<WhoAmIScreen> createState() => _WhoAmIScreenState();
}

class _WhoAmIScreenState extends State<WhoAmIScreen>
    with SingleTickerProviderStateMixin {
  final _voice = BoojhoVoice.instance;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  late List<WhoAmI> _puzzles;
  int _index = 0;
  int _cluesSeen = 1;

  /// The answers in the order shown (right one mixed in).
  List<String> _choices = [];
  String? _picked;
  int _score = 0;
  int _right = 0;
  int _celebrate = 0;
  bool _done = false;
  int _best = 0;
  bool _newBest = false;

  WhoAmI get _puzzle => _puzzles[_index];
  WhoAmIText get _text => _puzzle.text;
  bool get _answered => _picked != null;
  bool get _gotIt => _picked == _text.answer;

  @override
  void initState() {
    super.initState();
    WhoAmIBest.load().then((best) {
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
    _puzzles = widget.puzzles ?? whoAmIRound();
    _index = 0;
    _score = 0;
    _right = 0;
    _done = false;
    _newBest = false;
    _setUpPuzzle();
  }

  void _setUpPuzzle() {
    _cluesSeen = 1;
    _picked = null;
    _choices = [_text.answer, ..._text.wrong]..shuffle();
  }

  void _nextClue() {
    if (_answered || _cluesSeen >= _text.clues.length) return;
    HapticFeedback.selectionClick();
    setState(() => _cluesSeen++);
  }

  void _pick(String choice) {
    if (_answered) return;
    final right = choice == _text.answer;
    final points = right ? whoAmIPoints(_cluesSeen) : 0;
    setState(() {
      _picked = choice;
      if (right) {
        _score += points;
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
        ? tr('Yes! I am {answer}. +{n} points!', {
            'answer': t.answer,
            'n': whoAmIPoints(_cluesSeen),
          })
        : tr('Not quite! I am {answer}.', {'answer': t.answer});
    return '$first ${t.fact}';
  }

  void _next() {
    if (_index + 1 < _puzzles.length) {
      setState(() {
        _index++;
        _setUpPuzzle();
      });
      _voice.stop();
      return;
    }
    final newBest = _score > _best;
    setState(() {
      _done = true;
      _newBest = newBest;
      if (newBest) _best = _score;
    });
    if (newBest) WhoAmIBest.save(_score);
    HapticFeedback.heavyImpact();
    _voice.say(
      '${tr('You scored {n} points!', {'n': _score})} '
      '${newBest ? tr('That’s a new best!') : tr('Play again for new puzzles!')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamLight,
      body: SafeArea(child: _done ? _results() : _playing()),
    );
  }

  // ---------- A puzzle ----------

  Widget _playing() {
    final t = _text;
    final maxPoints = _puzzles.length * whoAmIPoints(1);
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
                    tooltip: tr('Leave Who am I?'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Puzzle {n} of {total}', {
                            'n': _index + 1,
                            'total': _puzzles.length,
                          }),
                          style: AppTextStyles.cardTitle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value:
                                (_index + (_answered ? 1 : 0)) /
                                _puzzles.length,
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
                      key: const Key('who-score'),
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
                  _ClueCard(
                    emoji: _puzzle.emoji,
                    clues: t.clues,
                    seen: _answered ? t.clues.length : _cluesSeen,
                    worth: _answered ? null : whoAmIPoints(_cluesSeen),
                  ),
                  if (!_answered && _cluesSeen < t.clues.length) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        key: const Key('who-next-clue'),
                        onPressed: _nextClue,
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
                        icon: const Text('🔍', style: TextStyle(fontSize: 17)),
                        label: Text(tr('Show next clue (−10 points)')),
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
                        key: const Key('who-next'),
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
                          _index + 1 < _puzzles.length
                              ? tr('Next puzzle')
                              : tr('See my score'),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    tr('Up to {n} points in this round', {'n': maxPoints}),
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

  // ---------- The round's score ----------

  Widget _results() {
    final maxPoints = _puzzles.length * whoAmIPoints(1);
    final line = _newBest
        ? tr('A new best! You are a real detective. 🕵️')
        : _right == 0
        ? tr('These were tricky! Play again: every round has new puzzles.')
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
                        decoration: const BoxDecoration(
                          color: AppColors.amber,
                          shape: BoxShape.circle,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$_score',
                              key: const Key('who-final-score'),
                              style: AppTextStyles.display.copyWith(
                                fontSize: 54,
                              ),
                            ),
                            Text(
                              tr('of {n} points', {'n': maxPoints}),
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
                          'total': _puzzles.length,
                        }),
                        style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tr('Your best: {n}', {'n': _best}),
                        style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 18),
                      ValueListenableBuilder<bool>(
                        valueListenable: _voice.isSpeaking,
                        builder: (context, speaking, _) => _BoojhoBox(
                          clock: _clock,
                          speaking: speaking,
                          hop: _newBest ? 1 : 0,
                          line: line,
                          onTap: () => _voice.sayNow(line),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr('Who am I? is practice: no XP, just fun.'),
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
                    backgroundColor: AppColors.ink,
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

// ---------- Small pieces ----------

/// The white card with the clues: seen ones in full, the rest locked.
class _ClueCard extends StatelessWidget {
  const _ClueCard({
    required this.emoji,
    required this.clues,
    required this.seen,
    required this.worth,
  });

  final String emoji;
  final List<String> clues;
  final int seen;

  /// Points a right answer is worth now (null once answered).
  final int? worth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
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
                  seen >= clues.length && worth == null ? emoji : '🕵️',
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr('WHO AM I?'),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.indigo,
                    fontSize: 14,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              if (worth != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amberLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    tr('Worth {n}', {'n': worth!}),
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.ink,
                      fontSize: 12.5,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < clues.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: i < seen
                  ? TweenAnimationBuilder<double>(
                      key: ValueKey('clue-$i-${clues[i]}'),
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 350),
                      builder: (context, v, child) => Opacity(
                        opacity: v,
                        child: Transform.translate(
                          offset: Offset(0, 8 * (1 - v)),
                          child: child,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ClueNumber(n: i + 1),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              clues[i],
                              style: AppTextStyles.display.copyWith(
                                fontSize: 17,
                                height: 1.3,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Row(
                      children: [
                        _ClueNumber(n: i + 1, locked: true),
                        const SizedBox(width: 10),
                        Text(
                          tr('🔒 Clue {n}', {'n': i + 1}),
                          style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                        ),
                      ],
                    ),
            ),
        ],
      ),
    );
  }
}

class _ClueNumber extends StatelessWidget {
  const _ClueNumber({required this.n, this.locked = false});

  final int n;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: locked ? AppColors.track : AppColors.indigo,
        shape: BoxShape.circle,
      ),
      child: Text(
        '$n',
        style: AppTextStyles.label.copyWith(
          color: locked ? AppColors.muted : AppColors.white,
          fontSize: 13,
        ),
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
