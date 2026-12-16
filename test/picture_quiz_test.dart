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
import 'package:jaknow/screens/picture_quiz_screen.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/services/picture_service.dart';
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
    await tester.ensureVisible(find.text('Current affairs'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Current affairs'));
    await settle(tester);
    expect(find.byType(NewsScreen), findsOneWidget);
    await tester.tap(find.text('Pictures'));
    await settle(tester);
    expect(find.byType(NewsScreen), findsNothing);
    expect(find.text('Picture quiz'), findsOneWidget);
  });

  group('Pictures from the server', () {
    tearDown(PictureService.instance.reset);

    Map<String, dynamic> row(
      String key, {
      String set = 'news',
      String? path,
      String added = '2026-01-01',
    }) => {
      'key': key,
      'set_id': set,
      'question': 'Q $key?',
      'options': ['Right', 'B', 'C', 'D'],
      'explanation': 'Because.',
      'question_hi': 'प्रश्न?',
      'options_hi': ['सही', 'ख', 'ग', 'घ'],
      'explanation_hi': 'क्योंकि।',
      'credit': 'Photo: someone',
      'image_path': path,
      'added_on': added,
    };

    test('rows become sets; new photos come from the picture store', () {
      final builtInKey = pictureSets.first.puzzles.first.key;
      final sets = picturesFromRows(
        [
          {
            'id': 'news',
            'title': 'In the news',
            'title_hi': 'ख़बरों में',
            'emoji': '📰',
          },
          {'id': 'empty', 'title': 'Empty', 'title_hi': 'खाली', 'emoji': '❔'},
        ],
        [
          row(builtInKey), // built in: the app's own copy
          row('brand_new', path: 'brand_new.jpg', added: '2026-12-10'),
          row('not_in_app'), // no photo anywhere: left out
        ],
        (path) => 'https://example.org/pictures/$path',
      )!;
      expect(sets.map((s) => s.id), ['news']); // the empty set is left out
      final puzzles = sets.single.puzzles;
      expect(puzzles.map((p) => p.key), [builtInKey, 'brand_new']);
      expect(puzzles[0].image, 'assets/pictures/$builtInKey.jpg');
      expect(puzzles[1].image, 'https://example.org/pictures/brand_new.jpg');
      expect(puzzles[1].isFresh(DateTime(2026, 12, 15)), isTrue);
      expect(puzzles[1].isFresh(DateTime(2027, 2, 15)), isFalse);
    });

    test('new pictures come up first more often than old ones', () {
      final old = pictureSets.first.puzzles.take(9).toList();
      final fresh = PicturePuzzle(
        key: 'fresh',
        credit: '',
        question: 'q',
        options: const ['a', 'b', 'c', 'd'],
        explanation: '',
        questionHi: 'q',
        optionsHi: const ['a', 'b', 'c', 'd'],
        explanationHi: '',
        addedOn: DateTime(2026, 12, 10),
      );
      var firsts = 0;
      for (var seed = 0; seed < 2000; seed++) {
        final order = freshFirst(
          [...old, fresh],
          Random(seed),
          DateTime(2026, 12, 15),
        );
        expect(order.length, 10);
        if (order.first.key == 'fresh') firsts++;
      }
      // 1 in 10 if all were equal; a 3x weight gives 1 in 4.
      expect(firsts / 2000, greaterThan(0.18));
    });

    testWidgets('the Pictures tab shows a set that is only on the server', (
      tester,
    ) async {
      tallScreen(tester);
      (Backend.instance as MemoryBackend).serverPictures = [
        PictureSet(
          id: 'space',
          title: 'Space missions',
          titleHi: 'अंतरिक्ष मिशन',
          emoji: '🚀',
          puzzles: [pictureSets.first.puzzles.first],
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const PictureQuizScreen()),
      );
      await settle(tester);
      expect(find.textContaining('Space missions'), findsOneWidget);
      expect(PictureService.instance.current.single.id, 'space');
    });
  });
}
