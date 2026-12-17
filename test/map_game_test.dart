import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/india_map.dart';
import 'package:jaknow/data/map_quiz.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/map_game_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:jaknow/widgets/india_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('India map', () {
    test('has all 28 states and 8 UTs, with India’s official outline', () {
      expect(indiaMapRings.length, 36);
      // Ladakh UT includes Gilgit-Baltistan and Aksai Chin, as on the
      // official map: it reaches the far north.
      final ladakhTop = indiaMapRings['Ladakh']!
          .expand((r) => [for (var i = 1; i < r.length; i += 2) r[i]])
          .reduce((a, b) => a < b ? a : b);
      expect(ladakhTop, lessThan(5));
      for (final rings in indiaMapRings.values) {
        for (final ring in rings) {
          expect(ring.length.isEven, isTrue);
          expect(ring.length, greaterThanOrEqualTo(8));
        }
      }
      expect(indiaMapLabels.keys.toSet(), indiaMapRings.keys.toSet());
    });

    test('each label point finds its own state', () {
      for (final entry in indiaMapLabels.entries) {
        final at = Offset(entry.value.$1, entry.value.$2);
        expect(stateAt(at), entry.key, reason: entry.key);
      }
    });

    test('the open sea far from India is no state', () {
      expect(stateAt(const Offset(100, 1000)), isNull);
    });
  });

  group('Map questions', () {
    test('every place is on the map and has questions', () {
      expect(mapPlaces.length, greaterThanOrEqualTo(28));
      for (final p in mapPlaces) {
        expect(indiaMapRings.containsKey(p.key), isTrue, reason: p.key);
        expect(questionsFor(p).length, greaterThanOrEqualTo(2), reason: p.key);
      }
    });

    test('no question about a capital two states share', () {
      for (final key in ['Punjab', 'Haryana']) {
        final qs = questionsFor(placeByKey(key)!);
        expect(qs.any((q) => q.askEn.contains('capital')), isFalse);
      }
    });

    test('a round has 8 different states', () {
      final round = mapRound();
      expect(round.length, mapRoundSize);
      expect(round.map((q) => q.answer.key).toSet().length, mapRoundSize);
    });
  });

  Future<void> tapState(WidgetTester tester, String key) async {
    final map = find.byKey(const Key('india-map'));
    final box = tester.getRect(map);
    final scale = box.width / indiaMapWidth;
    final at = indiaMapLabels[key]!;
    await tester.tapAt(box.topLeft + Offset(at.$1 * scale, at.$2 * scale));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> open(WidgetTester tester, List<MapQuestion> round) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MapGameScreen(questions: round),
      ),
    );
    await tester.pump();
  }

  testWidgets('tapping the right state scores 10', (tester) async {
    final q = questionsFor(placeByKey('Rajasthan')!).first;
    await open(tester, [q]);
    expect(find.text('🗺️  Tap Rajasthan'), findsOneWidget);
    await tapState(tester, 'Rajasthan');
    expect(find.text('⭐ 10'), findsOneWidget);
    expect(find.textContaining('Right! That’s Rajasthan!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('map-next')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('a wrong state shows which one it was', (tester) async {
    final q = questionsFor(placeByKey('Kerala')!).first;
    await open(tester, [q]);
    await tapState(tester, 'Maharashtra');
    expect(find.text('⭐ 0'), findsOneWidget);
    expect(find.textContaining('That’s Maharashtra.'), findsOneWidget);
    expect(find.text(MapGameScreen.credit), findsOneWidget);
  });

  testWidgets('Home has a Map game card that opens it', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    final card = find.byKey(const Key('map-game-card'));
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(MapGameScreen), findsOneWidget);
  });
}
