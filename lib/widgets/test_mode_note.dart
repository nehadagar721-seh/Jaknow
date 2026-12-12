import 'package:flutter/material.dart';

import '../l10n/language.dart';
import '../services/backend.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// A red warning shown on Sign up / Log in when the app runs in TEST MODE
/// (built without env.json): accounts made here are not saved anywhere.
/// Shows nothing when the app is connected to Supabase.
class TestModeNote extends StatelessWidget {
  const TestModeNote({super.key});

  @override
  Widget build(BuildContext context) {
    if (Backend.instance.isConnected) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Text(
        tr(
          'Test mode: this app was built without env.json, so accounts are '
          'NOT saved. Build it with --dart-define-from-file=env.json.',
        ),
        style: AppTextStyles.cardBody.copyWith(
          color: AppColors.error,
          fontSize: 13,
        ),
      ),
    );
  }
}
