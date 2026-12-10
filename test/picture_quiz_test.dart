import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/daily_quiz.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/data/picture_quiz.dart';
import 'package:jaknow/data/quiz_questions.dart';
import 'package:jaknow/l10n/hindi.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/news_screen.dart';
import 'package:jaknow/screens/quiz_screen.dart';
import 'package:jaknow/services/sound_player.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/theme/app_theme.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    Backend.instance = MemoryBackend();
  });

  void tallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  test('every picture question is complete, with a real photo', () {
    expect(pictureSets, isNotEmpty);
    final keys = <String>{};
    for (final set in pictureSets) {
      expect(hindiWords[set.title], set.titleHi, reason: set.title);
      for (final p in set.puzzles) {
        expect(keys.add(p.key), isTrue, reason: 'repeated ${p.key}');
        expect(File(p.image).existsSync(), isTrue, reason: p.image);
        expect(p.credit, isNotEmpty);
        expect(p.options, hasLength(4));
        expect(p.optionsHi, hasLength(4));
        expect(p.options.toSet(), hasLength(4), reason: p.key);
        expect(p.optionsHi.toSet(), hasLength(4), reason: p.key);
        expect(p.explanation, isNotEmpty);
        expect(p.explanationHi, isNotEmpty);
      }
    }
  });

  test('a set\'s quiz has every picture, with the answers shuffled', () {
    final set = pictureSets.first;
    final quiz = set.quiz(Random(1));
    expect(quiz, hasLength(set.puzzles.length));
    for (final q in quiz) {
      final p = set.puzzles.firstWhere((p) => p.image == q.image);
      expect(q.correctAnswer, p.options.first);
      expect(q.imageCredit, p.credit);
    }
  });

  test('the daily quiz has 1 or 2 picture questions, same all day', () {
    for (final goal in [5, 10, 15]) {
      List<QuizQuestion> quiz() => dailyQuiz(
        courses: builtInCourses,
        level: 'Intermediate',
        day: DateTime.utc(2026, 12, 9),
        count: goal,
        pictures: picturesForGoal(goal),
      );
      final a = quiz();
      expect(a, hasLength(goal));
      final pics = a.where((q) => q.image != null).toList();
      expect(pics, hasLength(goal >= 10 ? 2 : 1));
      expect(a.first.image, isNull, reason: 'starts with a normal question');
      expect(pics.every((q) => q.imageCredit != null), isTrue);
      expect(
        quiz().map((q) => '${q.question}${q.image}${q.correctIndex}'),
        a.map((q) => '${q.question}${q.image}${q.correctIndex}'),
      );
    }
  });

  testWidgets('the Pictures tab opens the picture quiz', (tester) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    await tester.tap(find.text('Pictures'));
    await settle(tester);
    expect(find.text('Picture quiz'), findsOneWidget);
    expect(find.text(pictureSets.first.title), findsOneWidget);

    // Play a set: the first question shows its photo and credit.
    await tester.tap(find.text(pictureSets.first.title));
    await settle(tester);
    expect(
      pictureSets.first.puzzles.any(
        (p) => find.text(p.question).evaluate().isNotEmpty,
      ),
      isTrue,
    );
    expect(find.textContaining('Wikimedia Commons'), findsOneWidget);
  });

  testWidgets('a practice round ends without XP', (tester) async {
    tallScreen(tester);
    final set = pictureSets.first;
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    await tester.tap(find.text('Pictures'));
    await settle(tester);
    await tester.tap(find.text(set.title));
    await settle(tester);
    for (var i = 0; i < set.puzzles.length; i++) {
      // Tap the right answer of whichever picture is showing, then go on.
      final shown = set.puzzles.firstWhere(
        (p) => p.options.every((o) => find.text(o).evaluate().isNotEmpty),
      );
      await tester.tap(find.text(shown.options.first));
      await settle(tester);
      final last = i == set.puzzles.length - 1;
      await tester.tap(find.text(last ? 'See my score' : 'Next question'));
      await settle(tester);
    }
    expect(find.text('Picture quiz done!'), findsOneWidget);
    expect(find.text('XP earned'), findsNothing);
    expect(find.text('Score'), findsOneWidget);
  });

  testWidgets('tapping Pictures on News goes there through Home', (
    tester,
  ) async {
    tallScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    await tester.tap(find.text('Current affairs'));
    await settle(tester);
    expect(find.byType(NewsScreen), findsOneWidget);
    await tester.tap(find.text('Pictures'));
    await settle(tester);
    expect(find.byType(NewsScreen), findsNothing);
    expect(find.text('Picture quiz'), findsOneWidget);
  });

  testWidgets('a sound question has a play button', (tester) async {
    tallScreen(tester);
    SoundPlayer.enabled = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const QuizScreen(
          questions: [
            QuizQuestion(
              topic: 'Sounds',
              question: 'Which instrument is this?',
              options: ['Sitar', 'Tabla', 'Flute', 'Drum'],
              correctIndex: 0,
              explanation: 'The sitar has strings.',
              audio: 'assets/sounds/sitar.mp3',
              audioCredit: 'Recording: Someone, CC BY 4.0',
            ),
          ],
          practiceTitle: 'Sound quiz done!',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Play the sound'), findsOneWidget);
    expect(find.text('Recording: Someone, CC BY 4.0'), findsOneWidget);
    await tester.tap(find.text('Play the sound'));
    await tester.pump();
    expect(find.text('Stop'), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(find.text('Play the sound'), findsOneWidget);
  });
}
