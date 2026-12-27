import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/mistakes.dart';
import 'package:jaknow/data/quiz_questions.dart';
import 'package:jaknow/screens/quiz_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    MistakeBook.reset();
  });

  testWidgets('the right answer is not always A', (tester) async {
    tester.view.physicalSize = const Size(390, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // A lesson question written with the right answer first (A).
    const q = QuizQuestion(
      topic: 'History',
      question: 'Who built the Taj Mahal?',
      options: ['Shah Jahan', 'Akbar', 'Babur', 'Humayun'],
      correctIndex: 0,
      explanation: 'Shah Jahan built it for Mumtaz Mahal.',
    );
    final places = <int>{};
    for (var i = 0; i < 20; i++) {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          theme: AppTheme.light,
          home: const QuizScreen(questions: [q]),
        ),
      );
      await tester.pump();
      // Which row (A, B, C or D) shows the right answer this time?
      final ys = [for (final o in q.options) tester.getTopLeft(find.text(o)).dy]
        ..sort();
      places.add(ys.indexOf(tester.getTopLeft(find.text('Shah Jahan')).dy));
    }
    expect(places.length, greaterThan(1)); // it moves around

    // And tapping it still counts as right.
    await tester.tap(find.text('Shah Jahan'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Correct'), findsOneWidget);
  });
}
