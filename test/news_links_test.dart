import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/data/news_links.dart';
import 'package:jaknow/data/news_stories.dart';
import 'package:jaknow/screens/lesson_screen.dart';
import 'package:jaknow/screens/news_screen.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/theme/app_theme.dart';

List<String> ids(
  String headline, {
  String summary = '',
  String category = '',
}) => lessonsForNews(
  headline: headline,
  summary: summary,
  category: category,
  courses: builtInCourses,
).map((m) => m.lesson.id).toList();

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    Backend.instance = MemoryBackend();
  });

  group('News → lesson', () {
    test('every lesson id in the word list exists', () {
      final all = {
        for (final c in builtInCourses)
          for (final l in c.lessons) l.id,
      };
      for (final topic in newsTopics) {
        for (final id in topic.lessonIds) {
          expect(all, contains(id), reason: topic.words.first);
        }
      }
    });

    // Real headlines that were in the app's news.
    test('real headlines find the right lessons', () {
      expect(
        ids(
          'Gaganyaan: ISRO conducts new test to validate design of main parachute',
        ),
        ['bkj-science-6', 'bkj-science-5'],
      );
      expect(
        ids('States ask Centre for GST revenue loss compensation').first,
        'gk-economy-7',
      );
      expect(ids('In Bihar, everyone feels the pinch of inflation'), [
        'gk-economy-5',
      ]);
      expect(
        ids(
          'Vandalur tiger: Do conflict carnivores belong in rescue facilities?',
        ).first,
        'bkj-env-4',
      );
      expect(
        ids(
          'Hockey, cricket missing from initial IOC list for 2032 Brisbane Olympics',
        ).first,
        'gk-wsports-1',
      );
      expect(
        ids('Trump gives Xi the VIP treatment at G20').first,
        'bkj-world-6',
      );
      expect(
        ids(
          'A historic turning point in India-EU relations, says Modi as FTA is signed',
        ).first,
        'bkj-econ-8',
      );
      expect(
        ids('Sindarov — the new monarch on the chess throne').first,
        'bkj-sports-2',
      );
    });

    test('a cricket match against Sri Lanka is about cricket only', () {
      expect(
        ids(
          'India vs. Sri Lanka first ODI: Kusal’s ton trumps Kohli’s',
          category: 'Sports',
        ),
        everyElement(isNot(startsWith('bkj-world'))),
      );
    });

    test('common words in a summary don’t give silly lessons', () {
      expect(
        ids(
          'Milwaukee mosque opens doors day after deadly attack',
          summary: 'Leaders called for law enforcement to act.',
        ),
        isEmpty,
      );
      expect(
        ids(
          'A dent in the firewall',
          summary: 'A far-right party has formed a State government in Germany',
        ),
        isEmpty,
      );
    });

    test('every sample story has a lesson', () {
      for (final story in sampleStories) {
        expect(
          ids(story.headline, summary: story.paragraphs.join(' ')),
          isNotEmpty,
          reason: story.headline,
        );
      }
    });
  });

  testWidgets('a story’s 📚 lesson link opens the lesson', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final story = SupabaseBackend.newsFromRow({
      'category': 'Economy',
      'headline': 'States ask Centre for GST revenue loss compensation',
      'summary': 'The Finance Minister met the States before the Budget.',
      'source': 'The Hindu',
      'url': 'https://example.org/story',
      'news_date': '2026-11-20',
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: NewsScreen(stories: [story]),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Read story'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('📚 LEARN THE BACKGROUND'), findsOneWidget);
    expect(find.text('Taxes and GST'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('news-lesson-0')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('news-lesson-0')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(find.text('Taxes and GST'), findsWidgets);
  });
}
