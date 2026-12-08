import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../l10n/language.dart';
import 'boojho.dart';

/// The bar at the bottom: Home, Quiz, News, Pictures, Learn, Boojho.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({super.key, required this.selected, required this.onTap});

  /// The tab that's lit up: 'Home', 'Quiz', 'News', 'Pictures',
  /// 'Learn' or 'Boojho'.
  final String selected;

  /// Called with the tab's name when another tab is tapped.
  final ValueChanged<String> onTap;

  static const _tabs = [
    (Icons.home_outlined, 'Home'),
    (Icons.help_outline_rounded, 'Quiz'),
    (Icons.feed_outlined, 'News'),
    (Icons.photo_library_outlined, 'Pictures'),
    (Icons.school_outlined, 'Learn'),
    (Icons.person_outline_rounded, 'Boojho'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (final (icon, label) in _tabs)
                Expanded(
                  child: _BarItem(
                    icon: icon,
                    label: label,
                    selected: label == selected,
                    onTap: label == selected ? null : () => onTap(label),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.indigo : AppColors.muted;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (label == 'Boojho')
            // Boojho's own round face instead of an icon (a ring when lit).
            Container(
              width: 28,
              height: 28,
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppColors.indigo : AppColors.cardBorder,
              ),
              child: ClipOval(
                child: ColoredBox(
                  color: AppColors.amber,
                  child: Image.asset(Boojho.faceImage, fit: BoxFit.cover),
                ),
              ),
            )
          else
            Icon(icon, color: color, size: 25),
          const SizedBox(height: 3),
          Text(
            tr(label), // the tab's name in the chosen language
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardBody.copyWith(
              color: color,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
