import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/daily_quiz.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/data/quiz_questions.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/quiz_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  test('every question has 4 answers and a valid correct answer', () {
    expect(todaysQuiz, hasLength(5));
    for (final q in todaysQuiz) {
      expect(q.options, hasLength(4), reason: q.question);
      expect(q.correctIndex, inInclusiveRange(0, 3), reason: q.question);
      expect(q.options.toSet(), hasLength(4), reason: 'no repeated answers');
    }
  });

  testWidgets('Next is greyed out until you answer', (tester) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();

    expect(find.text('Question 1 of 5'), findsOneWidget);
    final next = find.widgetWithText(ElevatedButton, 'Next question');
    expect(tester.widget<ElevatedButton>(next).onPressed, isNull);

    await tester.tap(find.text(todaysQuiz[0].correctAnswer));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<ElevatedButton>(next).onPressed, isNotNull);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('BOOJHO EXPLAINS'), findsOneWidget);
  });

  testWidgets('a right answer pops a cheer; two in a row shows the chip', (
    tester,
  ) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();

    await tester.tap(find.text(todaysQuiz[0].correctAnswer));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Shabash!'), findsOneWidget);
    expect(find.textContaining('in a row'), findsNothing);
    // The cheer fades away by itself.
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(find.text('Next question'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text(todaysQuiz[1].correctAnswer));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Brilliant!'), findsOneWidget);
    expect(find.text('🔥 2 in a row!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a wrong answer pops no cheer', (tester) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();
    final q = todaysQuiz[0];
    await tester.tap(
      find.text(q.options.firstWhere((o) => o != q.correctAnswer)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Shabash!'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('a right answer moves on by itself; a wrong one waits', (
    tester,
  ) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();
    // Right answer: after the short pause question 2 shows, no tap needed.
    await tester.tap(find.text(todaysQuiz[0].correctAnswer));
    await tester.pump(QuizScreen.autoNextDelay);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(todaysQuiz[1].question), findsOneWidget);
    // Wrong answer: it stays on question 2 until Next is tapped.
    final q = todaysQuiz[1];
    await tester.tap(
      find.text(q.options.firstWhere((o) => o != q.correctAnswer)),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.text(q.question), findsOneWidget);
    await tester.tap(find.text('Next question'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(todaysQuiz[2].question), findsOneWidget);
  });

  testWidgets('a wrong answer shows the right one too', (tester) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();

    final q = todaysQuiz[0];
    final wrong = q.options.firstWhere((o) => o != q.correctAnswer);
    await tester.tap(find.text(wrong));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Your answer'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
  });

  testWidgets('the ✕ asks before leaving', (tester) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();
    await tester.tap(find.byTooltip('Leave quiz'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Leave the quiz?'), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Question 1 of 5'), findsOneWidget);
  });

  testWidgets('finishing shows results, then Home with a longer streak', (
    tester,
  ) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    await tester.tap(find.text('Take today’s quiz'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Today's questions come from the Library (a guest is Intermediate).
    // One of them is a picture question.
    final quiz = dailyQuiz(
      courses: builtInCourses,
      level: 'Intermediate',
      pictures: picturesForGoal(5),
    );
    expect(quiz.where((q) => q.image != null), hasLength(1));

    // Answer everything correctly except the last question.
    for (var i = 0; i < quiz.length; i++) {
      final q = quiz[i];
      final answer = i < quiz.length - 1
          ? q.correctAnswer
          : q.options.firstWhere((o) => o != q.correctAnswer);
      await tester.tap(find.text(answer));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    // The results appear first…
    expect(find.text('1-day streak!'), findsOneWidget); // first quiz ever
    expect(find.text('You answered 4 of 5 correctly'), findsOneWidget);
    expect(find.text('+40'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget); // 0 XP before + 40 = 40 of 100
    expect(find.textContaining('Well done!'), findsOneWidget);

    // …"Review my answers" lists every question…
    await tester.tap(find.text('Review my answers'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Your answers'), findsOneWidget);
    expect(find.textContaining('Right answer:'), findsOneWidget); // 1 wrong
    await tester.tapAt(const Offset(195, 20)); // tap above the panel to close
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // …Continue first pops up Paheli time (once a day); "Not now" closes
    // it and goes back to Home with the streak now at 1.
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('🧩 Paheli time!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('paheli-skip')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Ready to sharpen your mind?'), findsOneWidget);
    expect(find.text('1-day streak'), findsOneWidget);
    expect(find.text('Done for today. See you tomorrow!'), findsOneWidget);
    expect(find.textContaining('Your streak is now 1 day!'), findsOneWidget);
  });
}
