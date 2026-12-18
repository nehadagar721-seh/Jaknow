import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/leaderboard_screen.dart';
import 'package:jaknow/screens/lesson_screen.dart';
import 'package:jaknow/screens/quiz_results_screen.dart';
import 'package:jaknow/data/quiz_questions.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/theme/app_theme.dart';

void main() {
  /// Scrolls the Library list until [finder] is fully on screen.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 300));
  }

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    Backend.instance = MemoryBackend();
  });

  Future<void> signUp(String name, String mobile) async {
    final p = await Backend.instance.signUp(
      name: name,
      mobile: mobile,
      password: '123456',
    );
    await Backend.instance.saveChoices(p.copyWith(studentClass: 'Class 10'));
  }

  test('names on the board: first name + last initial only', () {
    expect(LeaderboardEntry.displayName('NEHA DAGAR'), 'Neha D.');
    expect(LeaderboardEntry.displayName('ravi'), 'Ravi');
    expect(LeaderboardEntry.displayName('  amit  kumar singh '), 'Amit K.');
  });

  test('lesson XP only for beating your best score', () async {
    await signUp('Neha', '9876543210');
    final b = Backend.instance;
    expect(
      await b.recordLessonQuiz(
        lessonId: 'ancient-india-2',
        correct: 2,
        total: 3,
      ),
      20,
    );
    expect(
      await b.recordLessonQuiz(
        lessonId: 'ancient-india-2',
        correct: 3,
        total: 3,
      ),
      10,
    );
    expect(
      await b.recordLessonQuiz(
        lessonId: 'ancient-india-2',
        correct: 1,
        total: 3,
      ),
      0,
    );
    expect(b.currentProfile!.xp, 30);
    final progress = await b.lessonProgress();
    expect(progress['ancient-india-2']?.bestScore, 3);
    expect(progress['ancient-india-2']?.completed, isTrue);
  });

  test('the daily quiz gives XP once a day', () async {
    await signUp('Neha', '9876543210');
    final b = Backend.instance;
    await b.recordQuiz(correct: 4, total: 5);
    await b.recordQuiz(correct: 5, total: 5); // practice round
    expect(b.currentProfile!.xp, 40);
    expect(b.currentProfile!.streakDays, 1);
  });

  test('the board is sorted by XP and marks you', () async {
    final b = Backend.instance;
    await signUp('Ravi Kumar', '9123456780');
    await b.recordQuiz(correct: 5, total: 5); // 50 XP
    await b.logOut();
    await signUp('NEHA DAGAR', '9876543210');
    await b.recordQuiz(correct: 3, total: 5); // 30 XP

    final week = await b.leaderboard(thisWeek: true);
    expect(week.map((e) => e.name), ['Ravi K.', 'Neha D.']);
    expect(week.map((e) => e.rank), [1, 2]);
    expect(week.last.isMe, isTrue);
    expect(week.first.isMe, isFalse);
  });

  group('Screens', () {
    void tallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    test('this quiz\'s XP is added to your row and you move up', () {
      LeaderboardEntry row(int rank, String name, int xp, {bool me = false}) =>
          LeaderboardEntry(
            rank: rank,
            name: name,
            studentClass: 'Class 8',
            xp: xp,
            streak: 0,
            isMe: me,
          );
      final board = leaderboardWithXp([
        row(1, 'Asha', 90),
        row(2, 'Ravi', 60),
        row(3, 'Meera', 40),
        row(4, 'Neha', 30, me: true),
      ], 40);
      expect(board.before, 4);
      expect(board.after, 2); // 70 XP passes Meera (40) and Ravi (60)
      expect(board.rows.map((r) => r.name), ['Asha', 'Neha', 'Ravi', 'Meera']);
      expect(board.rows[1].xp, 70);
      expect(board.rows.map((r) => r.rank), [1, 2, 3, 4]);
    });

    testWidgets('the quiz results end with this week\'s leaderboard', (
      tester,
    ) async {
      tallScreen(tester);
      final b = Backend.instance;
      await signUp('Ravi Kumar', '9123456780');
      await b.recordQuiz(correct: 3, total: 5);
      await b.logOut();
      await signUp('Neha Dagar', '9876543210');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: QuizResultsView(
              questions: todaysQuiz,
              picks: [for (final q in todaysQuiz) q.correctIndex],
              streakDays: 1,
              level: 2,
              levelName: 'Intermediate',
              xpBefore: 0,
              onContinue: () {},
            ),
          ),
        ),
      );
      await settle(tester);
      await tester.pump(const Duration(seconds: 2)); // confetti finishes
      await tester.ensureVisible(find.text('See full leaderboard →'));
      await settle(tester);
      expect(find.text('THIS WEEK’S LEADERBOARD'), findsOneWidget);
      // 5 right = +50 XP, which passes Ravi's 30.
      expect(find.text('You moved up 1 place! 🎉'), findsOneWidget);
      expect(find.text('Neha D. (you)'), findsOneWidget);
      expect(find.text('Ravi K.'), findsOneWidget);
    });

    testWidgets('the leaderboard shows everyone, you highlighted', (
      tester,
    ) async {
      tallScreen(tester);
      final b = Backend.instance;
      await signUp('Ravi Kumar', '9123456780');
      await b.recordQuiz(correct: 5, total: 5);
      await b.logOut();
      await signUp('Neha Dagar', '9876543210');
      await b.recordQuiz(correct: 2, total: 5);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const LeaderboardScreen()),
      );
      await settle(tester);
      expect(find.text('Ravi K.'), findsOneWidget);
      expect(find.text('Neha D. (you)'), findsOneWidget);
      expect(find.text('50 XP'), findsOneWidget);

      await tester.tap(find.byKey(const Key('board-everyone')));
      await settle(tester);
      await tester.tap(find.text('All time'));
      await settle(tester);
      expect(find.text('20 XP'), findsOneWidget);

      // Pull down to refresh.
      await tester.fling(find.text('Ravi K.'), const Offset(0, 400), 1000);
      await settle(tester);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Ravi K.'), findsOneWidget);
    });

    testWidgets('the league tab: banner, zones, and My class', (tester) async {
      tallScreen(tester);
      final b = Backend.instance;
      await signUp('Ravi Kumar', '9123456780'); // Class 10
      await b.recordQuiz(correct: 5, total: 5);
      await b.logOut();
      final asha = await b.signUp(
        name: 'Asha Rao',
        mobile: '9000000001',
        password: '123456',
      );
      await b.saveChoices(asha.copyWith(studentClass: 'Class 6'));
      await b.recordQuiz(correct: 1, total: 5);
      await b.logOut();
      await signUp('Neha Dagar', '9876543210'); // Class 10
      await b.recordQuiz(correct: 2, total: 5);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const LeaderboardScreen()),
      );
      await settle(tester);
      expect(find.byKey(const Key('league-banner')), findsOneWidget);
      expect(find.text('Bronze League'), findsOneWidget);
      // 3 players: only the top one (a third) moves up, to Silver.
      expect(find.text('Top 1 move up to Silver on Monday.'), findsOneWidget);
      expect(find.text('▲ MOVING UP'), findsOneWidget);
      expect(find.text('Asha R.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('board-myClass')));
      await settle(tester);
      expect(find.byKey(const Key('league-banner')), findsNothing);
      expect(find.text('Ravi K.'), findsOneWidget);
      expect(find.text('Neha D. (you)'), findsOneWidget);
      expect(find.text('Asha R.'), findsNothing); // Class 6

      await tester.tap(find.byKey(const Key('board-everyone')));
      await settle(tester);
      expect(find.text('Asha R.'), findsOneWidget);
    });

    test('who moves up and down, and days left', () {
      expect(leaguePromoteCount(1), 1);
      expect(leaguePromoteCount(3), 1);
      expect(leaguePromoteCount(9), 3);
      expect(leaguePromoteCount(20), 5);
      expect(leagueDemoteCount(9), 0);
      expect(leagueDemoteCount(20), 5);
      // 2026-12-14 was a Monday (India time, noon UTC).
      expect(leagueDaysLeft(DateTime.utc(2026, 12, 14, 6)), 7);
      expect(leagueDaysLeft(DateTime.utc(2026, 12, 20, 6)), 1);
    });

    testWidgets('Home shows your rank and opens the board', (tester) async {
      tallScreen(tester);
      await signUp('Neha Dagar', '9876543210');
      await Backend.instance.recordQuiz(correct: 4, total: 5);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      );
      await settle(tester);
      expect(find.text('Bronze League · #1 · 40 XP'), findsOneWidget);

      await tester.ensureVisible(find.text('Leaderboard'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Leaderboard'));
      await settle(tester);
      expect(find.text('Neha D. (you)'), findsOneWidget);
    });

    testWidgets('a course continues at the next unfinished lesson', (
      tester,
    ) async {
      tallScreen(tester);
      await signUp('Neha', '9876543210');
      await Backend.instance.recordLessonQuiz(
        lessonId: 'ancient-india-1',
        correct: 3,
        total: 3,
      );
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      );
      await settle(tester);
      // Learn → Library → the course → "Continue" at lesson 2.
      await tester.ensureVisible(find.text('Learn topics'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Learn topics'));
      await settle(tester);
      // This test user is in Class 10, so the Class 6 course is in Explore.
      await tester.tap(find.text('Explore more'));
      await settle(tester);
      await scrollTo(tester, find.text('Ancient India'));
      await tester.tap(find.text('Ancient India'));
      await settle(tester);
      await tester.tap(find.text('Continue: The Indus Valley Civilisation'));
      await settle(tester);
      expect(find.byType(LessonScreen), findsOneWidget);
      expect(find.text('Lesson 2 of 6'), findsOneWidget);
    });
  });
}
