import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/chat_stories.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/data/stories.dart';
import 'package:jaknow/screens/chat_story_screen.dart';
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

  group('Chat stories', () {
    test('every story is complete, Hindi matching English line by line', () {
      expect(chatStories.length, greaterThanOrEqualTo(10));
      final ids = <String>{};
      for (final s in chatStories) {
        expect(ids.add(s.id), isTrue, reason: 'repeated id ${s.id}');
        for (final text in [
          s.titleEn,
          s.titleHi,
          s.nameEn,
          s.nameHi,
          s.placeEn,
          s.placeHi,
        ]) {
          expect(text, isNotEmpty, reason: s.id);
        }
        expect(s.hi.length, s.en.length, reason: s.id);
        for (var i = 0; i < s.en.length; i++) {
          final en = s.en[i];
          final hi = s.hi[i];
          expect(hi.kind, en.kind, reason: '${s.id} line $i');
          expect(hi.options.length, en.options.length, reason: s.id);
          if (en.kind == ChatKind.choice) {
            expect(en.options.length, 2, reason: s.id);
            for (final o in [...en.options, ...hi.options]) {
              expect(o.ask, isNotEmpty);
              expect(o.reply, isNotEmpty);
            }
          } else {
            expect(en.text, isNotEmpty);
            expect(hi.text, isNotEmpty);
          }
        }
        final kinds = s.en.map((l) => l.kind).toList();
        expect(
          kinds.where((k) => k == ChatKind.choice).length,
          greaterThanOrEqualTo(2),
        );
        expect(
          kinds.where((k) => k == ChatKind.fact).length,
          greaterThanOrEqualTo(2),
        );
        expect(kinds.first, ChatKind.day, reason: s.id);
      }
    });

    test('each story read brings one new story', () {
      final first = chatStoryBatches.first;
      expect(chatStoryBatches.length, greaterThanOrEqualTo(2));
      for (final batch in chatStoryBatches) {
        expect(batch.length, 10);
      }

      var now = unlockedStories({});
      expect(now.stories, first);
      expect(now.newest, isEmpty); // no NEW tags on the first batch

      // 3 read: the first 3 stories of batch 2 appear, tagged NEW.
      final three = {for (final s in first.take(3)) s.id};
      now = unlockedStories(three);
      expect(now.stories, [...first, ...chatStoryBatches[1].take(3)]);
      expect(now.newest, chatStoryBatches[1].take(3).toList());
      // ...so 10 unread stories are still on show.
      expect(now.stories.where((s) => !three.contains(s.id)).length, 10);

      // Reading a NEW one brings the next one too.
      final four = {...three, chatStoryBatches[1].first.id};
      expect(unlockedStories(four).stories.length, 14);

      // All read: everything is shown, nothing more to add.
      final allRead = {for (final s in chatStories) s.id};
      expect(unlockedStories(allRead).stories, chatStories);
    });

    test('every story opens a lesson that exists', () {
      final ids = {
        for (final c in builtInCourses)
          for (final l in c.lessons) l.id,
      };
      for (final s in chatStories) {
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

  testWidgets('a chat plays: typing, replies, facts, then the lesson', (
    tester,
  ) async {
    bigScreen(tester);
    final story = chatStories.first;
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => ChatStoryScreen(story: story),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The date shows at once; the first message comes after "typing…".
    expect(find.text(story.en[0].text), findsOneWidget);
    expect(find.byKey(const Key('chat-typing')), findsOneWidget);
    expect(find.text(story.en[1].text), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(story.en[1].text), findsOneWidget);

    // Play to the end, always picking the first reply.
    var picked = 0;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 2));
      final option = find.byKey(const Key('chat-option-0'));
      if (option.evaluate().isNotEmpty) {
        await tester.tap(option);
        picked++;
      }
      if (find.byKey(const Key('chat-lesson')).evaluate().isNotEmpty) break;
    }
    expect(picked, story.en.where((l) => l.kind == ChatKind.choice).length);
    final firstChoice = story.en.firstWhere((l) => l.kind == ChatKind.choice);
    expect(find.text(firstChoice.options[0].reply), findsOneWidget);
    expect(find.text(firstChoice.options[1].reply), findsNothing);
    expect(await SeenStories.load(), contains(story.id));

    await tester.tap(find.byKey(const Key('chat-lesson')));
    await tester.pumpAndSettle();
    expect(result, 'lesson');
  });

  testWidgets('Home shows the story circles and opens a chat story', (
    tester,
  ) async {
    bigScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    expect(find.byKey(const Key('stories-row')), findsOneWidget);
    // Not watched yet, so it is near the front of the row.
    final story = chatStories[1];
    await tester.tap(find.byKey(Key('story-${story.id}')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ChatStoryScreen), findsOneWidget);
    expect(find.text(story.nameEn), findsOneWidget);
    // Leave, so no timer is left running.
    await tester.tap(find.byKey(const Key('chat-back')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(ChatStoryScreen), findsNothing);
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

  // Last, because it marks every batch-1 story as read.
  testWidgets('Home shows new stories, tagged NEW, as stories are read', (
    tester,
  ) async {
    bigScreen(tester);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pump();
    final next = chatStoryBatches[1].first;
    // (Earlier tests may have read a story or two, so check the last one.)
    final last = chatStoryBatches[1].last;
    expect(find.byKey(Key('story-${last.id}')), findsNothing);

    for (final s in chatStoryBatches.first) {
      await SeenStories.markSeen(s.id);
    }
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(key: UniqueKey()),
      ),
    );
    await tester.pump();
    expect(find.byKey(Key('story-${next.id}')), findsOneWidget);
    expect(find.byKey(Key('story-new-${next.id}')), findsOneWidget);
  });
}
