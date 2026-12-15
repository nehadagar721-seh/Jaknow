import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A picture-quiz photo: one built into the app ('assets/...') or one
/// from the server ('https://...'). While a server photo loads it shows a
/// small spinner; a missing photo shows a plain picture icon, not a crash.
class QuizPicture extends StatelessWidget {
  const QuizPicture(
    this.path, {
    super.key,
    this.fit = BoxFit.contain,
    this.iconSize = 24,
  });

  final String path;
  final BoxFit fit;
  final double iconSize;

  static bool isOnline(String path) =>
      path.startsWith('https://') || path.startsWith('http://');

  @override
  Widget build(BuildContext context) {
    Widget broken(BuildContext _, Object _, StackTrace? _) => Center(
      child: Icon(Icons.image_outlined, color: AppColors.muted, size: iconSize),
    );
    if (!isOnline(path)) {
      return Image.asset(path, fit: fit, errorBuilder: broken);
    }
    return Image.network(
      path,
      fit: fit,
      errorBuilder: broken,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
    );
  }
}
