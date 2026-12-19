import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/hindi/hindi_content.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/screens/boojho_chat_screen.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/services/lesson_finder.dart';
import 'package:jaknow/theme/app_theme.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Lesson finder', () {
    List<String> titles(String q, List<Course> courses) => [
      for (final m in LessonFinder.find(q, courses)) m.lesson.title,
    ];

    test('finds lessons for questions from the chapters', () {
      final found = LessonFinder.find(
        'Who founded the Mughal empire?',
        builtInCourses,
      );
      expect(found, isNotEmpty);
      expect(found.length, lessThanOrEqualTo(3));
      expect(
        found.any((m) => m.lesson.title.toLowerCase().contains('mughal')),
        isTrue,
        reason: titles(
          'Who founded the Mughal empire?',
          builtInCourses,
        ).join(', '),
      );
    });

    test('finds Hindi lessons for Hindi questions', () {
      final hindi = [
        for (final c in builtInCourses)
          Course(
            id: c.id,
            title: c.title,
            subject: c.subject,
            section: c.section,
            lessons: [for (final l in c.lessons) hindiLessons[l.id] ?? l],
          ),
      ];
      final found = LessonFinder.find('मुगल साम्राज्य किसने बनाया?', hindi);
      expect(found, isNotEmpty);
      expect(found.first.lesson.title, contains('मुग़ल'));
    });

    test('without the AI, picks the sentences that answer the question', () {
      const q = 'Who built the Taj Mahal?';
      final best = LessonFinder.find(q, builtInCourses).first;
      expect(
        LessonFinder.bestSentences(q, best.lesson),
        contains('Shah Jahan'),
      );
    });

    test('finds nothing for questions not in the app', () {
      expect(
        LessonFinder.find(
          'What will the weather be on Mars tomorrow?',
          builtInCourses,
        ),
        isEmpty,
      );
      expect(LessonFinder.find('hello', builtInCourses), isEmpty);
    });
  });

  group('Chat with Boojho AI', () {
    Future<void> openChat(WidgetTester tester, String question) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: BoojhoChatScreen(firstQuestion: question),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
    }

    tearDown(() => Backend.instance = MemoryBackend());

    testWidgets('shows the AI answer with a link to the lesson', (
      tester,
    ) async {
      List<String>? sent;
      Backend.instance = MemoryBackend()
        ..boojhoAi = (question, ids) {
          sent = ids;
          return 'Babur founded the Mughal empire in 1526.';
        };
      await openChat(tester, 'Who founded the Mughal empire?');
      expect(sent, isNotEmpty);
      expect(
        find.text('Babur founded the Mughal empire in 1526.'),
        findsOneWidget,
      );
      expect(find.text('Read the lesson →'), findsOneWidget);
      expect(find.textContaining('From the lesson:'), findsOneWidget);
    });

    testWidgets('without the AI, Boojho answers from the lesson', (
      tester,
    ) async {
      Backend.instance = MemoryBackend(); // no AI in test mode
      await openChat(tester, 'What is inflation?');
      final best = LessonFinder.find(
        'What is inflation?',
        builtInCourses,
      ).first;
      expect(
        find.text(
          LessonFinder.bestSentences('What is inflation?', best.lesson),
        ),
        findsOneWidget,
      );
      expect(find.text('Read the lesson →'), findsOneWidget);
    });

    testWidgets('no lesson fits: the AI answers from general knowledge', (
      tester,
    ) async {
      List<String>? sent;
      Backend.instance = MemoryBackend()
        ..boojhoAi = (question, ids) {
          sent = ids;
          return 'Sunlight scatters, and blue scatters most.';
        };
      const question = 'Why do cats purr so much?';
      expect(LessonFinder.find(question, builtInCourses), isEmpty);
      await openChat(tester, question);
      expect(sent, isEmpty);
      expect(
        find.text('Sunlight scatters, and blue scatters most.'),
        findsOneWidget,
      );
      // Not from a lesson: no lesson link.
      expect(find.textContaining('From the lesson:'), findsNothing);
      expect(find.text('Read the lesson →'), findsNothing);
    });

    testWidgets('a follow-up keeps the last lesson and sends the chat', (
      tester,
    ) async {
      final sent = <List<String>>[];
      final backend = MemoryBackend()
        ..boojhoAi = (question, ids) {
          sent.add(ids);
          return 'Answer to: $question';
        };
      Backend.instance = backend;
      await openChat(tester, 'Who founded the Mughal empire?');
      await tester.enterText(find.byType(TextField), 'zzqx yyvw?');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(sent.length, 2);
      expect(sent[1], sent[0]); // same lessons as before
      expect(find.text('Answer to: zzqx yyvw?'), findsOneWidget);
      expect(
        backend.lastBoojhoHistory.map((m) => m.$2),
        containsAllInOrder([
          'Who founded the Mughal empire?',
          'Answer to: Who founded the Mughal empire?',
        ]),
      );
    });
  });
}
