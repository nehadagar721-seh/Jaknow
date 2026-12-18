import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/challenge.dart';
import 'package:jaknow/data/hindi/hindi_content.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/screens/challenge_screen.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('Challenge codes', () {
    test('a code gives back the same seed, score and time', () {
      final r = Random(1);
      for (var i = 0; i < 200; i++) {
        final c = Challenge.random(r).withResult(r.nextInt(6), r.nextInt(1000));
        final back = Challenge.fromCode(c.code)!;
        expect(back.seed, c.seed);
        expect(back.score, c.score);
        expect(back.seconds, c.seconds);
        expect(c.code, matches(RegExp(r'^[0-9A-Z]{4}-[0-9A-Z]{4}-[0-9A-Z]$')));
      }
    });

    test('codes can be typed loosely, but typos are caught', () {
      const c = Challenge(seed: 123456, score: 4, seconds: 38);
      final code = c.code;
      expect(Challenge.fromCode(code.toLowerCase())!.seed, 123456);
      expect(Challenge.fromCode(code.replaceAll('-', ' '))!.score, 4);
      // Change one letter: the check letter notices.
      final wrong = code.replaceRange(0, 1, code[0] == 'A' ? 'B' : 'A');
      expect(Challenge.fromCode(wrong), isNull);
      expect(Challenge.fromCode('hello'), isNull);
      expect(Challenge.fromCode(''), isNull);
    });

    test('the same seed gives the same questions, also in Hindi', () {
      final a = challengeQuestions(42, courses: builtInCourses);
      final b = challengeQuestions(42, courses: builtInCourses);
      expect(a, hasLength(challengeSize));
      expect(a.map((q) => q.question), b.map((q) => q.question));
      expect(a.map((q) => q.correctIndex), b.map((q) => q.correctIndex));
      expect(a.map((q) => q.question).toSet(), hasLength(challengeSize));

      // The Hindi lessons have the same questions in the same places.
      final hindi = challengeQuestions(42, courses: hindiCoursesForTest());
      expect(hindi.map((q) => q.correctIndex), a.map((q) => q.correctIndex));
      expect(hindi.first.question, isNot(a.first.question));
    });

    test('more right answers wins, then the faster one', () {
      int w(int a, int as, int b, int bs) => challengeWinner(
        myScore: a,
        mySeconds: as,
        theirScore: b,
        theirSeconds: bs,
      );
      expect(w(4, 90, 3, 10), 1);
      expect(w(3, 10, 4, 90), -1);
      expect(w(4, 30, 4, 40), 1);
      expect(w(4, 40, 4, 30), -1);
      expect(w(4, 30, 4, 30), 0);
    });

    test('every challenge course exists', () {
      final ids = builtInCourses.map((c) => c.id).toSet();
      expect(ids, containsAll(challengeCourseIds));
    });
  });

  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// Answers every question: the right one when [right] is true.
  Future<void> playAll(
    WidgetTester tester,
    int seed, {
    required bool right,
  }) async {
    final questions = challengeQuestions(seed);
    for (final q in questions) {
      final pick = right ? q.correctIndex : (q.correctIndex + 1) % 4;
      await tester.tap(find.byKey(Key('challenge-option-$pick')));
      await tester.pump();
      await tester.pump(ChallengeScreen.answerPause);
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('start a challenge, then send it on WhatsApp', (tester) async {
    bigScreen(tester);
    Uri? opened;
    ChallengeScreen.openLink = (uri) async {
      opened = uri;
      return true;
    };
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ChallengeScreen()),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('challenge-start')));
    await tester.pump();
    expect(find.text('Question 1 of 10'), findsOneWidget);

    // Always tap A; the score is read back from the code at the end.
    for (var i = 0; i < challengeSize; i++) {
      await tester.tap(find.byKey(const Key('challenge-option-0')));
      await tester.pump();
      await tester.pump(ChallengeScreen.answerPause);
      await tester.pump(const Duration(milliseconds: 100));
    }
    final codeText = tester.widget<SelectableText>(
      find.byKey(const Key('challenge-code')),
    );
    final mine = Challenge.fromCode(codeText.data!)!;
    expect(mine.score, inInclusiveRange(0, challengeSize));

    await tester.tap(find.byKey(const Key('challenge-share')));
    await tester.pump();
    expect(opened!.host, 'wa.me');
    final message = opened!.queryParameters['text']!;
    expect(message, contains(codeText.data!));
    expect(message, contains('${mine.score}/10'));

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a friend’s code: same questions, then who won', (tester) async {
    bigScreen(tester);
    Uri? opened;
    ChallengeScreen.openLink = (uri) async {
      opened = uri;
      return true;
    };
    const theirs = Challenge(seed: 777, score: 3, seconds: 50);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ChallengeScreen()),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('challenge-have-code')));
    await tester.pump();

    // A typo first.
    await tester.enterText(
      find.byKey(const Key('challenge-code-field')),
      'ABCD-EFGH-K',
    );
    await tester.tap(find.byKey(const Key('challenge-code-go')));
    await tester.pump();
    expect(find.textContaining('doesn’t look right'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('challenge-code-field')),
      theirs.code.toLowerCase(),
    );
    await tester.tap(find.byKey(const Key('challenge-code-go')));
    await tester.pump();
    expect(find.textContaining('Your friend got 3 out of 10'), findsOneWidget);

    await tester.tap(find.byKey(const Key('challenge-go')));
    await tester.pump();
    expect(find.text(challengeQuestions(777).first.question), findsOneWidget);
    await playAll(tester, 777, right: true);

    expect(find.byKey(const Key('challenge-verdict')), findsOneWidget);
    expect(find.text('You win! 🎉'), findsOneWidget);
    await tester.tap(find.byKey(const Key('challenge-share')));
    await tester.pump();
    final message = opened!.queryParameters['text']!;
    expect(message, contains('10/10'));
    expect(message, contains('you: 3/10'));
    expect(message, contains('I win!'));

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Home has a Challenge a friend card', (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    final card = find.byKey(const Key('challenge-card'));
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ChallengeScreen), findsOneWidget);
    expect(find.text('Start a challenge'), findsOneWidget);
  });
}

/// The library as the Hindi app sees it.
List<Course> hindiCoursesForTest() {
  return [
    for (final c in builtInCourses)
      Course(
        id: c.id,
        title: c.title,
        subject: c.subject,
        description: c.description,
        section: c.section,
        studentClass: c.studentClass,
        collection: c.collection,
        lessons: [for (final l in c.lessons) hindiLessons[l.id] ?? l],
      ),
  ];
}
