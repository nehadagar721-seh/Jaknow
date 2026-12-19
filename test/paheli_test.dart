import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/pahelis.dart';
import 'package:jaknow/screens/paheli_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    PaheliDays.reset();
  });

  test('every paheli has 3 different wrong answers in both languages', () {
    final all = [...gkPahelis, ...everydayPahelis];
    expect(gkPahelis.length, greaterThanOrEqualTo(30));
    expect(everydayPahelis.length, greaterThanOrEqualTo(35));
    expect(all.map((p) => p.id).toSet().length, all.length);
    for (final p in all) {
      for (final t in [p.en, p.hi]) {
        expect(t.wrong.length, 3, reason: p.id);
        expect({t.answer, ...t.wrong}.length, 4, reason: p.id);
        expect(t.riddle.trim(), isNotEmpty, reason: p.id);
        expect(t.hint.trim(), isNotEmpty, reason: p.id);
        expect(t.fact.trim(), isNotEmpty, reason: p.id);
      }
    }
  });

  test('3 GK + 7 everyday pahelis a day, same all day, new tomorrow', () {
    final day = DateTime(2026, 12, 19);
    final gk = gkPahelisFor(day);
    final more = morePahelisFor(day);
    expect(gk.length, 3);
    expect(more.length, 7);
    expect(gk.toSet().length, 3);
    expect(more.toSet().length, 7);
    expect(gkPahelisFor(DateTime(2026, 12, 19, 22)), gk);
    expect(gkPahelisFor(DateTime(2026, 12, 20)), isNot(gk));
    // No GK paheli repeats for 10 days (30 pahelis, 3 a day).
    final seen = <String>{
      for (var d = 0; d < 10; d++)
        for (final p in gkPahelisFor(day.add(Duration(days: d)))) p.id,
    };
    expect(seen.length, 30);
    expect(paheliPoints(right: true, usedHint: false), 20);
    expect(paheliPoints(right: true, usedHint: true), 10);
    expect(paheliPoints(right: false, usedHint: false), 0);
  });

  test(
    'Paheli time pops up once a day; the streak counts days in a row',
    () async {
      final d1 = DateTime(2026, 12, 19);
      expect(await PaheliDays.showToday(d1), isTrue);
      expect(await PaheliDays.showToday(d1), isFalse);
      expect(
        await PaheliDays.showToday(d1.add(const Duration(days: 1))),
        isTrue,
      );

      expect(await PaheliDays.playedToday(d1), 1);
      expect(await PaheliDays.playedToday(d1), 1);
      expect(await PaheliDays.playedToday(DateTime(2026, 12, 20)), 2);
      expect(await PaheliDays.streak(DateTime(2026, 12, 21)), 2);
      expect(await PaheliDays.streak(DateTime(2026, 12, 23)), 0);
      expect(await PaheliDays.playedToday(DateTime(2026, 12, 23)), 1);
    },
  );

  testWidgets('play 3 GK pahelis, then 7 more', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final gk = gkPahelis.take(3).toList();
    final more = everydayPahelis.take(7).toList();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PaheliScreen(gk: gk, more: more),
      ),
    );
    await tester.pump();
    expect(find.text('🧩 Paheli time!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('paheli-start')));
    await tester.pump();

    Future<void> answer(Paheli p, {required bool right}) async {
      final text = right ? p.en.answer : p.en.wrong.first;
      await tester.ensureVisible(find.text(text));
      await tester.tap(find.text(text));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.ensureVisible(find.byKey(const Key('paheli-next')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('paheli-next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    // 1st: the Hindi rhyme and its English meaning; hint, then right = 10.
    expect(find.text(gk[0].hi.riddle), findsOneWidget);
    expect(find.byKey(const Key('paheli-english')), findsOneWidget);
    await tester.tap(find.byKey(const Key('paheli-hint')));
    await tester.pump();
    expect(find.text('💡 ${gk[0].en.hint}'), findsOneWidget);
    await answer(gk[0], right: true);
    // 2nd right = 20, 3rd wrong = 0.
    await answer(gk[1], right: true);
    await answer(gk[2], right: false);

    expect(find.text('Pahelis done!'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('paheli-final-score'))).data,
      '30',
    );
    expect(find.text('🔥 Paheli streak: 1 day'), findsOneWidget);

    await tester.tap(find.byKey(const Key('paheli-more')));
    await tester.pump();
    expect(find.text('Paheli 1 of 7'), findsOneWidget);
    for (final p in more) {
      await answer(p, right: true);
    }
    expect(find.text('Paheli champion! 🏆'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('paheli-final-score'))).data,
      '140',
    );
    // After the 7 more, only Done is left.
    expect(find.byKey(const Key('paheli-more')), findsNothing);
    expect(find.byKey(const Key('paheli-done')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  test('random everyday batches skip the ones already played', () {
    final first = randomEverydayPahelis();
    expect(first.length, 7);
    final second = randomEverydayPahelis(
      exclude: first.map((p) => p.id).toSet(),
    );
    expect(second.length, 7);
    expect(second.toSet().intersection(first.toSet()), isEmpty);
    // Too few left: starts again from the whole pool.
    final almostAll = everydayPahelis.skip(3).map((p) => p.id).toSet();
    expect(randomEverydayPahelis(exclude: almostAll).length, 7);
  });

  testWidgets('any time: straight into 7 everyday pahelis, then 7 new ones', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final more = everydayPahelis.take(7).toList();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PaheliScreen.anyTime(more: more),
      ),
    );
    await tester.pump();
    expect(find.text('🧩 Paheli time!'), findsNothing); // no intro
    expect(find.text('Paheli 1 of 7'), findsOneWidget);
    for (final p in more) {
      await tester.ensureVisible(find.text(p.en.answer));
      await tester.tap(find.text(p.en.answer));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.ensureVisible(find.byKey(const Key('paheli-next')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('paheli-next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.text('Paheli champion! 🏆'), findsOneWidget);
    // "7 more" keeps coming, with new pahelis.
    await tester.tap(find.byKey(const Key('paheli-more')));
    await tester.pump();
    expect(find.text('Paheli 1 of 7'), findsOneWidget);
    for (final p in more) {
      expect(find.text(p.hi.riddle), findsNothing);
    }
    await tester.pump(const Duration(seconds: 3));
  });
}
