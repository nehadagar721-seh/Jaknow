import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/map_quiz.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho.dart';
import '../widgets/confetti_burst.dart';
import '../widgets/india_map.dart';

/// The best map game score, saved on this phone.
class MapGameBest {
  MapGameBest._();

  static const _key = 'map_game_best';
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

/// 🗺️ Map game: tap the right state on India's map.
/// Practice only: no XP and no streak.
class MapGameScreen extends StatefulWidget {
  const MapGameScreen({super.key, this.questions});

  /// The round to play (tests pass their own); otherwise a random one.
  final List<MapQuestion>? questions;

  /// Shown under the map (the data's licence asks for it).
  static const String credit =
      'Map: DataMeet India community (CC BY 4.0), India’s official boundary';

  @override
  State<MapGameScreen> createState() => _MapGameScreenState();
}

class _MapGameScreenState extends State<MapGameScreen>
    with SingleTickerProviderStateMixin {
  final _voice = BoojhoVoice.instance;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();
  final _zoom = TransformationController();

  late List<MapQuestion> _round;
  int _index = 0;
  int _score = 0;
  int _right = 0;

  /// The state tapped for this question (null = not answered yet).
  String? _tapped;
  int _celebrate = 0;
  bool _done = false;
  int _best = 0;
  bool _newBest = false;

  MapQuestion get _question => _round[_index];
  bool get _gotIt => _tapped == _question.answer.key;

  @override
  void initState() {
    super.initState();
    MapGameBest.load().then((best) {
      if (mounted) setState(() => _best = best);
    });
    _newRound();
  }

  @override
  void dispose() {
    _voice.stop();
    _clock.dispose();
    _zoom.dispose();
    super.dispose();
  }

  void _newRound() {
    _round = widget.questions ?? mapRound();
    _index = 0;
    _score = 0;
    _right = 0;
    _tapped = null;
    _done = false;
    _newBest = false;
    _zoom.value = Matrix4.identity();
  }

  void _tap(String state) {
    if (_tapped != null || _done) return;
    final right = state == _question.answer.key;
    setState(() {
      _tapped = state;
      if (right) {
        _score += mapPointsEach;
        _right++;
        _celebrate++;
      }
    });
    right ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact();
    _voice.say(_line());
  }

  String _line() {
    if (_gotIt) return '${tr('Right!')} ${_question.fact}';
    final tapped = placeByKey(_tapped!)?.name ?? _tapped!;
    return '${tr('That’s {state}.', {'state': tapped})} ${_question.fact}';
  }

  void _next() {
    _voice.stop();
    _zoom.value = Matrix4.identity();
    if (_index + 1 < _round.length) {
      setState(() {
        _index++;
        _tapped = null;
      });
      return;
    }
    final newBest = _score > _best;
    setState(() {
      _done = true;
      _newBest = newBest;
      if (newBest) _best = _score;
    });
    if (newBest) MapGameBest.save(_score);
    HapticFeedback.heavyImpact();
    _voice.say(
      '${tr('You scored {n} points!', {'n': _score})} '
      '${newBest ? tr('That’s a new best!') : tr('Play again for new states!')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamLight,
      body: SafeArea(child: _done ? _results() : _playing()),
    );
  }

  // ---------- A question ----------

  Widget _playing() {
    final q = _question;
    final answered = _tapped != null;
    final colours = <String, Color>{
      if (answered) q.answer.key: AppColors.success,
      if (answered && !_gotIt) _tapped!: AppColors.error,
    };
    final names = <String, String>{
      if (answered) q.answer.key: q.answer.name,
      if (answered && !_gotIt) _tapped!: placeByKey(_tapped!)?.name ?? _tapped!,
    };
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BackCircleButton(
                    icon: Icons.close_rounded,
                    tooltip: tr('Leave map game'),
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
                                (_index + (answered ? 1 : 0)) / _round.length,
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
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.cardBorder, width: 1.2),
                ),
                child: Text(
                  '🗺️  ${q.ask}',
                  key: const Key('map-question'),
                  style: AppTextStyles.display.copyWith(
                    fontSize: 18,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.skyLight,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InteractiveViewer(
                    transformationController: _zoom,
                    maxScale: 6,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: IndiaMap(
                          key: const Key('india-map'),
                          colours: colours,
                          names: names,
                          onTapState: _tap,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                answered
                    ? MapGameScreen.credit
                    : tr('Pinch to zoom in on small states.'),
                textAlign: TextAlign.center,
                style: AppTextStyles.subtitle.copyWith(fontSize: 11.5),
              ),
              if (answered) ...[
                const SizedBox(height: 8),
                ValueListenableBuilder<bool>(
                  valueListenable: _voice.isSpeaking,
                  builder: (context, speaking, _) => _BoojhoLine(
                    clock: _clock,
                    speaking: speaking,
                    hop: _gotIt ? _celebrate : 0,
                    text: _line(),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    key: const Key('map-next'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.inkSurface,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: const StadiumBorder(),
                      textStyle: AppTextStyles.button.copyWith(fontSize: 17),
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
        Positioned.fill(
          child: ConfettiBurst(
            trigger: _celebrate,
            pieces: 36,
            origin: const Alignment(0, -0.5),
          ),
        ),
      ],
    );
  }

  // ---------- The round's score ----------

  Widget _results() {
    final maxPoints = _round.length * mapPointsEach;
    final line = _newBest
        ? tr('A new best! You know India’s map really well. 🗺️')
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
                              key: const Key('map-final-score'),
                              style: AppTextStyles.display.copyWith(
                                fontSize: 54,
                              ),
                            ),
                            Text(
                              tr('of {n} points', {'n': maxPoints}),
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
                        tr('{n} of {total} found', {
                          'n': _right,
                          'total': _round.length,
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
                        builder: (context, speaking, _) => _BoojhoLine(
                          clock: _clock,
                          speaking: speaking,
                          hop: _newBest ? 1 : 0,
                          text: line,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tr('The map game is practice: no XP, just fun.'),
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
      padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.amberLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          HappyHop(
            trigger: hop,
            child: BoojhoAvatar(
              animation: clock,
              isSpeaking: speaking,
              size: 40,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.speech.copyWith(
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
