import 'package:flutter/material.dart';

import '../data/legal.dart';
import '../l10n/language.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';

/// Shows the Terms of Use or the Privacy Policy (from `data/legal.dart`).
/// The text is in English, like legal pages usually are.
class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.doc});

  final LegalDoc doc;

  /// Opens [doc] on top of the current screen.
  static void open(BuildContext context, LegalDoc doc) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => LegalScreen(doc: doc)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(
              children: [
                BackCircleButton(onPressed: () => Navigator.of(context).pop()),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    doc.title,
                    style: AppTextStyles.display.copyWith(fontSize: 26),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              tr('Last updated: {date}', {'date': legalUpdated}),
              style: AppTextStyles.subtitle.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 18),
            for (final section in doc.sections) ...[
              Text(
                section.heading,
                style: AppTextStyles.cardTitle.copyWith(
                  fontSize: 17,
                  color: AppColors.indigo,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                section.body,
                style: AppTextStyles.body.copyWith(fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Terms of Use · Privacy Policy" links, for the end of Profile.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.link.copyWith(fontSize: 14);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(
          key: const Key('terms-link'),
          onPressed: () => LegalScreen.open(context, termsOfUse),
          child: Text(tr('Terms of Use'), style: style),
        ),
        Text('·', style: AppTextStyles.subtitle),
        TextButton(
          key: const Key('privacy-link'),
          onPressed: () => LegalScreen.open(context, privacyPolicy),
          child: Text(tr('Privacy Policy'), style: style),
        ),
      ],
    );
  }
}
