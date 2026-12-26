import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/mistakes.dart';
import 'package:jaknow/data/quiz_questions.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/quiz_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:jaknow/widgets/boojho.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    MistakeBook.reset();
  });

  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  test('a happy mood jumps, a sad one droops', () {
    expect(moodMove(BoojhoMood.happy, 0.25).dy, lessThan(0)); // up
    expect(moodMove(BoojhoMood.happy, 1).dy, closeTo(0, 0.001)); // landed
    expect(moodMove(BoojhoMood.sad, 1).dy, greaterThan(0)); // down
    expect(moodMove(BoojhoMood.normal, 0.5).dy, 0);
  });

  testWidgets('Home: Boojho waves, dozes off, and a touch wakes him', (
    tester,
  ) async {
    tallScreen(tester);
    final before = HomeScreen.dozeAfter;
    HomeScreen.dozeAfter = const Duration(seconds: 5);
    addTearDown(() => HomeScreen.dozeAfter = before);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const HomeScreen(name: 'Neha'),
      ),
    );
    await tester.pump();
    BoojhoMood mood() => tester.widget<Boojho>(find.byType(Boojho)).mood;
    expect(mood(), BoojhoMood.wave);
    await tester.pump(const Duration(seconds: 4));
    expect(mood(), BoojhoMood.normal);
    await tester.pump(const Duration(seconds: 6));
    expect(mood(), BoojhoMood.sleepy);
    await tester.tapAt(const Offset(200, 10));
    await tester.pump();
    expect(mood(), BoojhoMood.wave); // woke up
    await tester.pump(const Duration(seconds: 3));
    expect(mood(), BoojhoMood.normal);
  });

  testWidgets('Quiz: happy for a right answer, sad for a wrong one', (
    tester,
  ) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();
    BoojhoMood mood() =>
        tester.widget<BoojhoAvatar>(find.byType(BoojhoAvatar).first).mood;
    expect(mood(), BoojhoMood.normal);
    final q = todaysQuiz[0];
    await tester.tap(
      find.text(q.options.firstWhere((o) => o != q.correctAnswer)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(mood(), BoojhoMood.sad);
    await tester.tap(find.text('Next question'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(mood(), BoojhoMood.normal);
    await tester.tap(find.text(todaysQuiz[1].correctAnswer));
    await tester.pump(const Duration(milliseconds: 300));
    expect(mood(), BoojhoMood.happy);
  });
}
