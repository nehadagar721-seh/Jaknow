import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/on_this_day.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/on_this_day_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('On this day events', () {
    test('real dates, one event per date, filled in', () {
      expect(historyEvents.length, greaterThanOrEqualTo(60));
      final dates = <int>{};
      for (final e in historyEvents) {
        expect(
          dates.add(e.dayOfYear),
          isTrue,
          reason: 'two events on ${e.day}/${e.month}',
        );
        // A real calendar date (2000 is a leap year).
        final d = DateTime(2000, e.month, e.day);
        expect(d.month == e.month && d.day == e.day, isTrue);
        expect(e.year, inInclusiveRange(1500, 2026));
        expect(e.en, isNotEmpty);
        expect(e.hi, isNotEmpty);
        // The year is the question, so the text doesn't give it away.
        expect(e.en, isNot(contains('${e.year}')));
        expect(e.hi, isNot(contains('${e.year}')));
      }
      // Every month has something.
      expect(historyEvents.map((e) => e.month).toSet().length, 12);
    });

    test('today\'s event, or the next one coming up', () {
      final today = historyFor(DateTime(2026, 8, 15));
      expect(today.isToday, isTrue);
      expect(today.event.year, 1947);

      final next = historyFor(DateTime(2026, 8, 16));
      expect(next.isToday, isFalse);
      expect(next.event.month, 8);
      expect(next.event.day, greaterThan(16));

      // After the last event of the year: wraps to January.
      final wrap = historyFor(DateTime(2026, 12, 31));
      expect(wrap.event.month, 1);
    });

    test('four different years to guess, with the right one', () {
      final years = yearChoices(1947, 2026);
      expect(years.length, 4);
      expect(years.toSet().length, 4);
      expect(years, contains(1947));
      expect(years.every((y) => y <= 2026), isTrue);
      // A recent event never offers a year in the future.
      expect(yearChoices(2023, 2026).every((y) => y <= 2026), isTrue);
      expect(yearChoices(2023, 2026).length, 4);
    });
  });

  testWidgets('guessing the right year celebrates and says how long ago', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OnThisDayScreen(today: DateTime(2026, 8, 15)),
      ),
    );
    await tester.pump();
    expect(find.text('📅 ON THIS DAY'), findsOneWidget);
    expect(find.text('India became free from British rule.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('year-1947')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('Yes! It was 1947. That is 79 years ago.'),
      findsOneWidget,
    );
    // More events from August, with their years.
    expect(find.text('MORE IN AUGUST'), findsOneWidget);
    expect(find.text('2023'), findsWidgets);
  });

  testWidgets('a wrong year shows the right one', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: OnThisDayScreen(today: DateTime(2026, 8, 15)),
      ),
    );
    await tester.pump();
    final wrong = yearChoices(1947, 2026).firstWhere((y) => y != 1947);
    await tester.tap(find.byKey(Key('year-$wrong')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('It was 1947. That is 79 years ago.'), findsOneWidget);
  });

  testWidgets('Home has an On this day card that opens it', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    final card = find.byKey(const Key('on-this-day-card'));
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Guess the year →'), findsOneWidget);
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(OnThisDayScreen), findsOneWidget);
  });
}
