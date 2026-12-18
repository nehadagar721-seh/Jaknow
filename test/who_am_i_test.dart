import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/who_am_i.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/who_am_i_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('Who am I? puzzles', () {
    test('every puzzle is complete in English and Hindi', () {
      expect(whoAmIPuzzles.length, greaterThanOrEqualTo(20));
      final ids = <String>{};
      for (final p in whoAmIPuzzles) {
        expect(ids.add(p.id), isTrue, reason: 'repeated id ${p.id}');
        for (final t in [p.en, p.hi]) {
          expect(t.clues.length, 4, reason: p.id);
          expect(t.wrong.length, 3, reason: p.id);
          expect({t.answer, ...t.wrong}.length, 4, reason: p.id);
          expect(t.fact, isNotEmpty, reason: p.id);
          for (final clue in t.clues) {
            expect(clue, isNot(contains(t.answer)), reason: p.id);
          }
        }
      }
    });

    test('fewer clues give more points', () {
      expect([1, 2, 3, 4].map(whoAmIPoints), [40, 30, 20, 10]);
    });

    test('a round has 5 different puzzles', () {
      final round = whoAmIRound();
      expect(round.length, whoAmIRoundSize);
      expect(round.map((p) => p.id).toSet().length, whoAmIRoundSize);
    });
  });

  Future<void> open(WidgetTester tester, List<WhoAmI> puzzles) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: WhoAmIScreen(puzzles: puzzles),
      ),
    );
    await tester.pump();
  }

  testWidgets('clues open one by one and a right answer scores', (
    tester,
  ) async {
    final p = whoAmIPuzzles.first;
    await open(tester, [p]);
    expect(find.text(p.en.clues[0]), findsOneWidget);
    expect(find.text(p.en.clues[1]), findsNothing);
    expect(find.text('Worth 40'), findsOneWidget);

    await tester.tap(find.byKey(const Key('who-next-clue')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(p.en.clues[1]), findsOneWidget);
    expect(find.text('Worth 30'), findsOneWidget);

    await tester.tap(find.text(p.en.answer));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('⭐ 30'), findsOneWidget);
    expect(find.textContaining(p.en.fact), findsOneWidget);

    await tester.tap(find.byKey(const Key('who-next')));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('New best! 🎉'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
  });

  testWidgets('a wrong answer scores nothing and shows the answer', (
    tester,
  ) async {
    final p = whoAmIPuzzles[1];
    await open(tester, [p, whoAmIPuzzles[2]]);
    await tester.tap(find.text(p.en.wrong.first));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('⭐ 0'), findsOneWidget);
    expect(
      find.textContaining('Not quite! I am ${p.en.answer}.'),
      findsOneWidget,
    );
    // All clues are shown after answering.
    expect(find.text(p.en.clues.last), findsOneWidget);
    await tester.tap(find.byKey(const Key('who-next')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Puzzle 2 of 2'), findsOneWidget);
  });

  testWidgets('Home has a Who am I? card that opens the puzzles', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    final card = find.byKey(const Key('who-am-i-card'));
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(card);
    await tester
        .pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 2),
        )
        .catchError((_) => 0);
    expect(find.byType(WhoAmIScreen), findsOneWidget);
  });
}
