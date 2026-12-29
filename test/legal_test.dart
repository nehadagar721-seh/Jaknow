import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/legal.dart';
import 'package:jaknow/screens/legal_screen.dart';
import 'package:jaknow/theme/app_theme.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('both pages have their sections and a way to contact us', () {
    for (final doc in [privacyPolicy, termsOfUse]) {
      expect(doc.sections.length, greaterThanOrEqualTo(8));
      expect(doc.sections.last.heading, 'Contact us');
      expect(doc.sections.last.body, isNotEmpty);
      final headings = doc.sections.map((s) => s.heading).toList();
      expect(headings.toSet().length, headings.length, reason: doc.title);
    }
    final privacy = privacyPolicy.sections.map((s) => s.heading);
    expect(privacy, containsAll(['Users under 18', 'Phone permissions']));
    // The email, once filled in, must look like an email.
    if (supportEmail.isNotEmpty) {
      expect(supportEmail, matches(RegExp(r'^[^@\s]+@[^@\s]+\.[a-z]+$')));
    }
  });

  testWidgets('Profile links open the Terms and the Privacy Policy', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: Center(child: LegalLinks())),
      ),
    );
    await tester.tap(find.byKey(const Key('privacy-link')));
    await tester.pumpAndSettle();
    expect(find.text('Who we are'), findsOneWidget);
    expect(find.textContaining('Last updated'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('terms-link')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to JaKnow'), findsOneWidget);
  });
}
