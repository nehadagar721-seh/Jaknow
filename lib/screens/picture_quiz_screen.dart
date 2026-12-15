import 'package:flutter/material.dart';

import '../data/picture_quiz.dart';
import '../l10n/language.dart';
import '../services/backend.dart';
import '../services/picture_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/app_bottom_bar.dart';
import '../widgets/quiz_picture.dart';
import 'quiz_screen.dart';

/// The Pictures tab: picture quizzes ("Which monument is this?"), one card
/// per set (monuments, landmarks, famous Indians, flags).
///
/// Practice only: no XP or streak. Tapping another tab closes this screen
/// and hands the tab's name back to Home (Navigator.pop(label)).
///
/// The sets come from the server (PictureService), so new pictures arrive
/// without a new app; until it answers (or when offline) the built-in
/// pictures show. Tests can pass [sets] instead.
class PictureQuizScreen extends StatefulWidget {
  const PictureQuizScreen({super.key, this.sets});

  final List<PictureSet>? sets;

  @override
  State<PictureQuizScreen> createState() => _PictureQuizScreenState();
}

class _PictureQuizScreenState extends State<PictureQuizScreen> {
  late List<PictureSet> sets = widget.sets ?? PictureService.instance.current;

  @override
  void initState() {
    super.initState();
    if (widget.sets == null) {
      PictureService.instance.load().then((latest) {
        if (mounted) setState(() => sets = latest);
      });
    }
  }

  void _onTab(BuildContext context, String label) {
    if (label == 'Home') {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pop(label);
    }
  }

  void _play(BuildContext context, PictureSet set) {
    final profile = Backend.instance.currentProfile;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          questions: set.quiz(),
          streakDays: profile?.currentStreak(DateTime.now()) ?? 0,
          practiceTitle: tr('Picture quiz done!'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamLight,
      bottomNavigationBar: AppBottomBar(
        selected: 'Pictures',
        onTap: (label) => _onTab(context, label),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(
              tr('Picture quiz'),
              style: AppTextStyles.display.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 4),
            Text(
              tr('Look at the picture and guess. Practice for fun: no XP.'),
              style: AppTextStyles.subtitle,
            ),
            const SizedBox(height: 18),
            for (final set in sets) ...[
              _SetCard(set: set, onTap: () => _play(context, set)),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

/// One set: its first picture, its name and how many pictures it has.
class _SetCard extends StatelessWidget {
  const _SetCard({required this.set, required this.onTap});

  final PictureSet set;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 140,
              child: ColoredBox(
                color: AppColors.cream,
                child: QuizPicture(set.cover, fit: BoxFit.cover, iconSize: 40),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
              child: Row(
                children: [
                  Text(set.emoji, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(set.name, style: AppTextStyles.cardTitle),
                        Text(
                          tr('{n} pictures', {'n': set.puzzles.length}),
                          style: AppTextStyles.cardBody,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.indigo,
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
