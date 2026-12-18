import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/quiz_mix.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/quiz_mix_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('Quiz mix content', () {
    test('true or false: unique, both kinds, filled in', () {
      expect(trueFalseQuestions.length, greaterThanOrEqualTo(30));
      expect(
        trueFalseQuestions.map((q) => q.id).toSet().length,
        trueFalseQuestions.length,
      );
      final trues = trueFalseQuestions.where((q) => q.isTrue).length;
      expect(trues, greaterThan(10));
      expect(trueFalseQuestions.length - trues, greaterThan(10));
      for (final q in trueFalseQuestions) {
        for (final s in [
          q.statementEn,
          q.explainEn,
          q.statementHi,
          q.explainHi,
        ]) {
          expect(s, isNotEmpty, reason: q.id);
        }
        // The explanation starts with the verdict.
        expect(
          q.explainEn.startsWith(q.isTrue ? 'True' : 'False'),
          isTrue,
          reason: q.id,
        );
        expect(
          q.explainHi.startsWith(q.isTrue ? 'सही' : 'ग़लत'),
          isTrue,
          reason: q.id,
        );
      }
    });

    int yearOf(String y) {
      final n = int.parse(RegExp(r'\d+').firstMatch(y)!.group(0)!);
      return y.contains('BCE') ? -n : n;
    }

    test('timelines: 4 events each, oldest first, different years', () {
      expect(timelineSets.length, greaterThanOrEqualTo(10));
      for (final set in timelineSets) {
        expect(set.events.length, 4, reason: set.id);
        final years = set.events.map((e) => yearOf(e.yearEn)).toList();
        for (var i = 1; i < years.length; i++) {
          expect(years[i], greaterThan(years[i - 1]), reason: set.id);
        }
        for (final e in set.events) {
          expect(e.hi, isNotEmpty);
          expect(e.yearHi, isNotEmpty);
        }
      }
    });

    test('match sets: 4 pairs, no repeated sides', () {
      expect(matchSets.length, greaterThanOrEqualTo(10));
      for (final set in matchSets) {
        expect(set.pairs.length, 4, reason: set.id);
        expect(set.pairs.map((p) => p.leftEn).toSet().length, 4);
        expect(set.pairs.map((p) => p.rightEn).toSet().length, 4);
        expect(set.pairs.map((p) => p.leftHi).toSet().length, 4);
        expect(set.pairs.map((p) => p.rightHi).toSet().length, 4);
      }
    });

    test('a round mixes all three and is worth 140', () {
      final round = quizMixRound();
      expect(round.length, 10);
      expect(round.where((c) => c.trueFalse != null).length, 6);
      expect(round.where((c) => c.timeline != null).length, 2);
      expect(round.where((c) => c.match != null).length, 2);
      // Never the same timeline or pairs twice in one round.
      expect(
        round.map((c) => c.timeline).whereType<Object>().toSet().length,
        2,
      );
      expect(round.map((c) => c.match).whereType<Object>().toSet().length, 2);
      expect(round.fold(0, (s, c) => s + c.maxPoints), 140);
      expect(matchPoints(0), 20);
      expect(matchPoints(2), 10);
      expect(matchPoints(9), 0);
    });
  });

  Future<void> open(WidgetTester tester, List<MixChallenge> round) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: QuizMixScreen(challenges: round),
      ),
    );
    await tester.pump();
  }

  testWidgets('true or false: a right answer gives 10 and explains', (
    tester,
  ) async {
    final q = trueFalseQuestions.first; // true
    await open(tester, [MixChallenge.trueFalse(q)]);
    expect(find.text(q.statementEn), findsOneWidget);
    await tester.tap(find.byKey(const Key('tf-true')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('⭐ 10'), findsOneWidget);
    expect(find.text(q.explainEn), findsOneWidget);
    await tester.tap(find.byKey(const Key('mix-next')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('10'), findsOneWidget);
    expect(find.text('of 10 points'), findsOneWidget);
  });

  testWidgets('timeline: tapping oldest to newest scores 20', (tester) async {
    final set = timelineSets.first;
    await open(tester, [MixChallenge.timeline(set)]);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(Key('event-$i')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('timeline-check')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('⭐ 20'), findsOneWidget);
    expect(find.text(set.events.first.yearEn), findsOneWidget);
  });

  testWidgets('timeline: tapping a number again takes it back', (tester) async {
    await open(tester, [MixChallenge.timeline(timelineSets.first)]);
    await tester.tap(find.byKey(const Key('event-3')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('event-3')));
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(Key('event-$i')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const Key('timeline-check')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('⭐ 20'), findsOneWidget);
  });

  testWidgets('match: one mistake costs 5 points', (tester) async {
    await open(tester, [MixChallenge.match(matchSets.first)]);
    // A wrong try first.
    await tester.tap(find.byKey(const Key('left-0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('right-1')));
    await tester.pump(const Duration(milliseconds: 400));
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(Key('left-$i')));
      await tester.pump();
      await tester.tap(find.byKey(Key('right-$i')));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('⭐ 15'), findsOneWidget);
    expect(find.text('All matched! Mistakes: 1'), findsOneWidget);
  });

  testWidgets('Home has a Quiz mix card that opens it', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    final card = find.byKey(const Key('quiz-mix-card'));
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(QuizMixScreen), findsOneWidget);
  });
}
