import 'package:flutter/material.dart';

import '../l10n/language.dart';

/// Shows a short "coming soon" message at the bottom of the screen.
/// Used by buttons whose screen hasn't been built yet.
void showComingSoon(BuildContext context, String what) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(tr('{what} is coming soon!', {'what': what})),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
}
