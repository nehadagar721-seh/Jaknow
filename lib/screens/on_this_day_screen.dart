import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/daily_quiz.dart';
import '../data/on_this_day.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho.dart';
import '../widgets/confetti_burst.dart';

/// 📅 On this day in history: today's event (or the next one coming up),
/// a "guess the year" question, and more events from the same month.
class OnThisDayScreen extends StatefulWidget {
  const OnThisDayScreen({super.key, this.today});

  /// India's date (tests pass their own).
  final DateTime? today;

  @override
  State<OnThisDayScreen> createState() => _OnThisDayScreenState();
}

class _OnThisDayScreenState extends State<OnThisDayScreen>
    with SingleTickerProviderStateMixin {
  final _voice = BoojhoVoice.instance;
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  late final DateTime _today = widget.today ?? indiaToday();
  late final _found = historyFor(_today);
  HistoryEvent get _event => _found.event;
  late final List<int> _years = yearChoices(_event.year, _today.year);
  int? _picked;
  int _celebrate = 0;

  @override
  void dispose() {
    _voice.stop();
    _clock.dispose();
    super.dispose();
  }

  void _pick(int year) {
    if (_picked != null) return;
    final right = year == _event.year;
    setState(() {
      _picked = year;
      if (right) _celebrate++;
    });
    right ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact();
    _voice.say(_boojhoLine());
  }

  String _boojhoLine() {
    final right = _picked == _event.year;
    final ago = _today.year - _event.year;
    return '${right ? tr('Yes! It was {year}.', {'year': _event.year}) : tr('It was {year}.', {'year': _event.year})} '
        '${ago > 0 ? tr('That is {n} years ago.', {'n': ago}) : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final e = _event;
    final more = sameMonth(e);
    return Scaffold(
      backgroundColor: AppColors.creamLight,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Row(
                  children: [
                    BackCircleButton(
                      tooltip: tr('Back'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        tr('On this day'),
                        style: AppTextStyles.headingMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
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
                          _DateBadge(month: e.month, day: e.day),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _found.isToday
                                      ? tr('📅 ON THIS DAY')
                                      : tr('📅 COMING UP'),
                                  style: AppTextStyles.label.copyWith(
                                    color: AppColors.indigo,
                                    fontSize: 13,
                                    letterSpacing: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  dayAndMonth(e.month, e.day),
                                  style: AppTextStyles.display.copyWith(
                                    fontSize: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        e.text,
                        style: AppTextStyles.display.copyWith(
                          fontSize: 20,
                          height: 1.3,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  tr('IN WHICH YEAR DID THIS HAPPEN?'),
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.muted,
                    fontSize: 13,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.6,
                  children: [
                    for (final y in _years)
                      _YearButton(
                        key: Key('year-$y'),
                        year: y,
                        look: _picked == null
                            ? 0
                            : y == e.year
                            ? 1
                            : y == _picked
                            ? 2
                            : 3,
                        onTap: () => _pick(y),
                      ),
                  ],
                ),
                if (_picked != null) ...[
                  const SizedBox(height: 14),
                  ValueListenableBuilder<bool>(
                    valueListenable: _voice.isSpeaking,
                    builder: (context, speaking, _) => GestureDetector(
                      onTap: () => _voice.sayNow('${e.year}. ${e.text}'),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                        decoration: BoxDecoration(
                          color: AppColors.amberLight,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          children: [
                            HappyHop(
                              trigger: _picked == e.year ? _celebrate : 0,
                              child: BoojhoAvatar(
                                animation: _clock,
                                isSpeaking: speaking,
                                size: 44,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _boojhoLine(),
                                style: AppTextStyles.speech.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                if (more.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    tr('MORE IN {month}', {
                      'month': monthName(e.month).toUpperCase(),
                    }),
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.muted,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final m in more) ...[
                    _MoreRow(event: m),
                    const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
            Positioned.fill(
              child: ConfettiBurst(
                trigger: _celebrate,
                pieces: 40,
                origin: const Alignment(0, -0.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A little tear-off calendar page.
class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.month, required this.day});

  final int month;
  final int day;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.amberLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.indigo,
            padding: const EdgeInsets.symmetric(vertical: 3),
            alignment: Alignment.center,
            child: Text(
              Language.isHindi
                  ? monthName(month)
                  : monthName(month).substring(0, 3).toUpperCase(),
              style: AppTextStyles.label.copyWith(
                color: AppColors.white,
                fontSize: 11.5,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              '$day',
              style: AppTextStyles.display.copyWith(fontSize: 28),
            ),
          ),
        ],
      ),
    );
  }
}

class _YearButton extends StatelessWidget {
  const _YearButton({
    super.key,
    required this.year,
    required this.look,
    required this.onTap,
  });

  final int year;

  /// 0 = not answered, 1 = right, 2 = wrong pick, 3 = faded.
  final int look;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border) = switch (look) {
      1 => (AppColors.successLight, AppColors.success),
      2 => (AppColors.errorLight, AppColors.error),
      3 => (AppColors.white, AppColors.cardBorder),
      _ => (AppColors.white, AppColors.line),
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
        child: Center(
          child: Text(
            '$year',
            style: AppTextStyles.display.copyWith(
              fontSize: 22,
              color: look == 3 ? AppColors.muted : AppColors.ink,
            ),
          ),
        ),
      ),
    );
    return look == 2 ? ShakeOnce(child: tile) : tile;
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.event});

  final HistoryEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder, width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayAndMonth(event.month, event.day),
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 13),
                ),
                Text(
                  '${event.year}',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.indigo,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              event.text,
              style: AppTextStyles.body.copyWith(fontSize: 14.5),
            ),
          ),
        ],
      ),
    );
  }
}
