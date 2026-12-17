import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/data/stories.dart';
import 'package:jaknow/screens/home_screen.dart';
import 'package:jaknow/screens/lesson_screen.dart';
import 'package:jaknow/screens/story_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
  });

  group('Stories', () {
    test('every story is complete in English and Hindi', () {
      expect(stories.length, greaterThanOrEqualTo(10));
      final ids = <String>{};
      for (final s in stories) {
        expect(ids.add(s.id), isTrue, reason: 'repeated id ${s.id}');
        expect(s.titleEn, isNotEmpty);
        expect(s.titleHi, isNotEmpty);
        expect(s.en.length, greaterThanOrEqualTo(5), reason: s.id);
        expect(s.hi.length, s.en.length, reason: s.id);
        for (var i = 0; i < s.en.length; i++) {
          expect(s.hi[i].emoji, s.en[i].emoji, reason: '${s.id} slide $i');
          expect(s.en[i].text, isNotEmpty);
          expect(s.hi[i].text, isNotEmpty);
        }
      }
    });

    test('every story opens a lesson that exists', () {
      final ids = {
        for (final c in builtInCourses)
          for (final l in c.lessons) l.id,
      };
      for (final s in stories) {
        expect(ids, contains(s.lessonId), reason: s.id);
      }
    });

    test('a lesson story has its title, key points and Remember', () {
      final lesson = builtInCourses.first.lessons.first;
      final slides = storyFromLesson(lesson);
      expect(slides.first.text, lesson.title);
      expect(slides.length, lesson.keyPoints.length + 2);
      expect(slides.last.text, contains(lesson.remember));
    });
  });

  void bigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('tapping goes forward and back; the end opens the lesson', (
    tester,
  ) async {
    bigScreen(tester);
    final story = stories.first;
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => StoryScreen(
                    title: story.title,
                    slides: story.slides,
                    storyId: story.id,
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(story.en[0].text), findsOneWidget);

    await tester.tap(find.byKey(const Key('story-next')));
    await tester.pumpAndSettle();
    expect(find.text(story.en[1].text), findsOneWidget);
    await tester.tap(find.byKey(const Key('story-back')));
    await tester.pumpAndSettle();
    expect(find.text(story.en[0].text), findsOneWidget);

    for (var i = 1; i < story.en.length; i++) {
      await tester.tap(find.byKey(const Key('story-next')));
      await tester.pumpAndSettle();
    }
    expect(find.text(story.en.last.text), findsOneWidget);
    expect(await SeenStories.load(), contains(story.id));

    await tester.tap(find.byKey(const Key('story-lesson')));
    await tester.pumpAndSettle();
    expect(result, 'lesson');
  });

  testWidgets('Home shows the story circles and opens a story', (tester) async {
    bigScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    expect(find.byKey(const Key('stories-row')), findsOneWidget);
    // Not watched yet, so it is near the front of the row.
    final story = stories[1];
    await tester.tap(find.byKey(Key('story-${story.id}')));
    await tester.pumpAndSettle();
    expect(find.byType(StoryScreen), findsOneWidget);
    expect(find.text(story.en.first.text), findsOneWidget);
  });

  testWidgets('a lesson can be watched as a story', (tester) async {
    bigScreen(tester);
    final course = builtInCourses.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LessonScreen(lessons: course.lessons, index: 0),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('watch-story')));
    await tester.pumpAndSettle();
    expect(find.byType(StoryScreen), findsOneWidget);
    expect(find.text(course.lessons.first.keyPoints.first), findsNothing);
    await tester.tap(find.byKey(const Key('story-next')));
    await tester.pumpAndSettle();
    expect(find.text(course.lessons.first.keyPoints.first), findsOneWidget);
  });
}
