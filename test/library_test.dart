import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/screens/lesson_screen.dart';
import 'package:jaknow/screens/library_screen.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/services/library_service.dart';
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
    preferFullRead = false;
  });

  test('every built-in lesson is complete and has a unique ID', () {
    final ids = <String>{};
    for (final course in builtInCourses) {
      expect(course.lessons, isNotEmpty, reason: course.id);
      if (course.section == CourseSection.forClass) {
        expect(course.studentClass, startsWith('Class '), reason: course.id);
      }
      for (final l in course.lessons) {
        expect(ids.add(l.id), isTrue, reason: 'duplicate ID ${l.id}');
        expect(l.keyPoints.length, greaterThanOrEqualTo(5), reason: l.id);
        expect(l.quiz, isNotEmpty, reason: l.id);
        expect(l.remember, isNotEmpty, reason: l.id);
        expect(l.sections, isNotEmpty, reason: '${l.id} needs a Full read');
        for (final q in l.quiz) {
          expect(q.options, hasLength(4), reason: q.question);
          expect(q.correctIndex, inInclusiveRange(0, 3), reason: q.question);
        }
      }
    }
  });

  test('the Indian Polity course has 10 lessons in 5 units', () {
    final polity = builtInCourses.firstWhere((c) => c.id == 'gk-polity');
    expect(polity.section, CourseSection.explore);
    expect(polity.collection, generalKnowledge);
    expect(polity.lessons, hasLength(10));
    expect(polity.lessons.map((l) => l.unit).toSet(), hasLength(5));
    expect(
      LibraryService.search(builtInCourses, 'article 32').length,
      greaterThanOrEqualTo(2),
    );
  });

  test('the History GK courses: Medieval (8) and Modern India (10)', () {
    final medieval = builtInCourses.firstWhere(
      (c) => c.id == 'gk-medieval-india',
    );
    final modern = builtInCourses.firstWhere((c) => c.id == 'gk-modern-india');
    expect(medieval.lessons, hasLength(8));
    expect(modern.lessons, hasLength(10));
    for (final course in [medieval, modern]) {
      expect(course.section, CourseSection.explore);
      expect(course.subject, 'History');
      for (final lesson in course.lessons) {
        expect(lesson.id, startsWith(course.id.replaceAll('-india', '')));
        expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
        expect(lesson.quiz.length, greaterThanOrEqualTo(3));
        for (final q in lesson.quiz) {
          expect(q.options, hasLength(4));
        }
      }
    }
    expect(
      LibraryService.search(builtInCourses, 'panipat').length,
      greaterThanOrEqualTo(3),
    );
  });

  test('the Indian Geography course has 10 lessons in 5 units', () {
    final geo = builtInCourses.firstWhere((c) => c.id == 'gk-indian-geography');
    expect(geo.subject, 'Geography');
    expect(geo.lessons, hasLength(10));
    expect(geo.lessons.map((l) => l.unit).toSet(), hasLength(5));
    for (final lesson in geo.lessons) {
      expect(lesson.id, startsWith('gk-geography-'));
      expect(lesson.sections.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
    expect(LibraryService.search(builtInCourses, 'monsoon'), isNotEmpty);
  });

  test('the World Geography course has 10 lessons in 5 units', () {
    final world = builtInCourses.firstWhere(
      (c) => c.id == 'gk-world-geography',
    );
    expect(world.lessons, hasLength(10));
    expect(world.lessons.map((l) => l.unit).toSet(), hasLength(5));
    for (final lesson in world.lessons) {
      expect(lesson.id, startsWith('gk-world-geo-'));
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      expect(lesson.sections.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
    expect(LibraryService.search(builtInCourses, 'everest'), isNotEmpty);
  });

  test('the Indian Economy course has 10 lessons in 5 units', () {
    final eco = builtInCourses.firstWhere((c) => c.id == 'gk-indian-economy');
    expect(eco.subject, 'Economy');
    expect(eco.lessons, hasLength(10));
    expect(eco.lessons.map((l) => l.unit).toSet(), hasLength(5));
    for (final lesson in eco.lessons) {
      expect(lesson.id, startsWith('gk-economy-'));
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      expect(lesson.sections.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
    expect(LibraryService.search(builtInCourses, 'gst'), isNotEmpty);
  });

  test('the World Sports course has 10 lessons in 5 units', () {
    final sports = builtInCourses.firstWhere((c) => c.id == 'gk-world-sports');
    expect(sports.subject, 'Sports');
    expect(sports.collection, generalKnowledge);
    expect(sports.lessons, hasLength(10));
    expect(sports.lessons.map((l) => l.unit).toSet(), hasLength(5));
    for (final lesson in sports.lessons) {
      expect(lesson.id, startsWith('gk-wsports-'));
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      expect(lesson.sections.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz, hasLength(7));
    }
    expect(LibraryService.search(builtInCourses, 'wimbledon'), isNotEmpty);
  });

  test('Bharat Ko Jano courses have 10 lessons in 5 units', () {
    for (final course in builtInCourses.where(
      (c) => c.collection == bharatKoJano,
    )) {
      expect(course.section, CourseSection.explore);
      expect(course.collection, bharatKoJano);
      expect(course.lessons, hasLength(10));
      expect(course.lessons.map((l) => l.unit).toSet(), hasLength(5));
      for (final lesson in course.lessons) {
        final headings = lesson.sections.map((s) => s.heading).toList();
        expect(headings.toSet(), hasLength(headings.length), reason: lesson.id);
      }
    }
    expect(
      builtInCourses
          .where((c) => c.collection == bharatKoJano)
          .map((c) => c.id),
      [
        'bkj-culture-heritage',
        'bkj-great-indians',
        'bkj-states-symbols',
        'bkj-knowledge-science',
        'bkj-india-world',
        'bkj-sports-india',
        'bkj-economy-agriculture',
        'bkj-democracy',
        'bkj-environment',
        'bkj-languages-literature',
        'bkj-defence-security',
      ],
    );
  });

  test('Class 5 has its own course: Our Environment', () {
    final c5 = builtInCourses.where((c) => c.studentClass == 'Class 5');
    expect(c5.map((c) => c.id), ['class5-evs']);
    final evs = c5.first;
    expect(evs.section, CourseSection.forClass);
    expect(evs.lessons, hasLength(9));
    for (final lesson in evs.lessons) {
      expect(lesson.id, startsWith('class5-evs-'));
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      // Class 5 Full reads are about half a page (250+ words).
      final words = lesson.sections
          .map((s) => s.text.split(RegExp(r'\s+')).length)
          .fold(0, (a, b) => a + b);
      expect(words, greaterThanOrEqualTo(250), reason: lesson.title);
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
  });

  test('Classes 6, 7 and 8 each have History, Geography and Civics', () {
    for (final grade in ['Class 6', 'Class 7', 'Class 8']) {
      final courses = builtInCourses.where((c) => c.studentClass == grade);
      expect(courses.map((c) => c.subject).toSet(), {
        'History',
        'Geography',
        'Politics',
      });
      for (final course in courses) {
        expect(course.section, CourseSection.forClass);
        expect(course.lessons.length, greaterThanOrEqualTo(6));
        for (final lesson in course.lessons) {
          expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
          expect(lesson.sections, isNotEmpty);
          expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
        }
      }
    }
  });

  test('Class 9 is split by subject, with long Full reads', () {
    final c9 = builtInCourses.where((c) => c.studentClass == 'Class 9');
    expect(c9.map((c) => c.subject), [
      'History',
      'Geography',
      'Politics',
      'Economy',
    ]);
    expect(c9.expand((c) => c.lessons), hasLength(9));
    for (final lesson in c9.expand((c) => c.lessons)) {
      final words = lesson.sections
          .map((s) => s.text.split(RegExp(r'\s+')).length)
          .fold(0, (a, b) => a + b);
      expect(words, greaterThanOrEqualTo(450), reason: lesson.title);
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
  });

  test('Class 10 has all four subjects (22 lessons), with page-long reads', () {
    final c10 = builtInCourses.where((c) => c.studentClass == 'Class 10');
    expect(c10.map((c) => c.id), [
      'class10-history',
      'class10-civics',
      'class10-geography',
      'class10-economics',
    ]);
    expect(c10.expand((c) => c.lessons), hasLength(22));
    for (final lesson in c10.expand((c) => c.lessons)) {
      final words = lesson.sections
          .map((s) => s.text.split(RegExp(r'\s+')).length)
          .fold(0, (a, b) => a + b);
      expect(words, greaterThanOrEqualTo(450), reason: lesson.title);
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
  });

  test('Class 12 courses (52 lessons) have page-long reads', () {
    final c12 = builtInCourses.where((c) => c.studentClass == 'Class 12');
    expect(c12.map((c) => c.id), [
      'class12-history',
      'class12-world-politics',
      'class12-politics-india',
      'class12-human-geography',
      'class12-india-people-economy',
      'class12-macroeconomics',
    ]);
    expect(c12.expand((c) => c.lessons), hasLength(52));
    for (final lesson in c12.expand((c) => c.lessons)) {
      expect(lesson.id, startsWith('class12-'));
      final words = lesson.sections
          .map((s) => s.text.split(RegExp(r'\s+')).length)
          .fold(0, (a, b) => a + b);
      expect(words, greaterThanOrEqualTo(450), reason: lesson.title);
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
  });

  test('Class 11 courses have page-long reads', () {
    final c11 = builtInCourses.where((c) => c.studentClass == 'Class 11');
    expect(c11.map((c) => c.id), [
      'class11-history',
      'class11-constitution',
      'class11-political-theory',
      'class11-physical-geography',
      'class11-india-geography',
      'class11-economic-development',
    ]);
    expect(c11.expand((c) => c.lessons), hasLength(48));
    for (final lesson in c11.expand((c) => c.lessons)) {
      expect(lesson.id, startsWith('class11-'));
      final words = lesson.sections
          .map((s) => s.text.split(RegExp(r'\s+')).length)
          .fold(0, (a, b) => a + b);
      expect(words, greaterThanOrEqualTo(450), reason: lesson.title);
      expect(lesson.keyPoints.length, greaterThanOrEqualTo(5));
      expect(lesson.quiz.every((q) => q.options.length == 4), isTrue);
    }
  });

  test('Class 6-8 and finished GK Full reads are a page long (450+)', () {
    final c6 = builtInCourses.where(
      (c) =>
          const ['Class 6', 'Class 7', 'Class 8'].contains(c.studentClass) ||
          const [
            'gk-polity',
            'gk-medieval-india',
            'gk-modern-india',
            'gk-indian-geography',
            'gk-world-geography',
            'gk-indian-economy',
            'gk-world-sports',
            'bkj-culture-heritage',
            'bkj-great-indians',
            'bkj-states-symbols',
            'bkj-knowledge-science',
            'bkj-india-world',
            'bkj-sports-india',
            'bkj-economy-agriculture',
            'bkj-democracy',
            'bkj-environment',
            'bkj-languages-literature',
            'bkj-defence-security',
          ].contains(c.id),
    );
    expect(c6, hasLength(27));
    for (final lesson in c6.expand((c) => c.lessons)) {
      final words = lesson.sections
          .map((s) => s.text.split(RegExp(r'\s+')).length)
          .fold(0, (a, b) => a + b);
      expect(words, greaterThanOrEqualTo(450), reason: lesson.title);
    }
  });

  test('every lesson id is unique', () {
    final ids = [
      for (final c in builtInCourses)
        for (final l in c.lessons) l.id,
    ];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('search finds lessons by any word', () {
    final results = LibraryService.search(builtInCourses, 'mauryan');
    final titles = results.map((r) => r.$1.lessons[r.$2].title).toList();
    expect(titles.first, 'The Mauryan Empire');
    expect(titles, contains('Kings, farmers and towns'));
    final class6 = LibraryService.search(builtInCourses, 'class 6 history');
    expect(class6.take(6).map((r) => r.$1.id).toSet(), {
      'class6-history-ancient-india',
    });
    expect(LibraryService.search(builtInCourses, 'zzzz'), isEmpty);
  });

  group('Screens', () {
    void tallScreen(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    Future<void> signUpIn(String studentClass) async {
      final p = await Backend.instance.signUp(
        name: 'Neha',
        mobile: '9876543210',
        password: '123456',
      );
      await Backend.instance.saveChoices(
        p.copyWith(studentClass: studentClass),
      );
    }

    testWidgets('a Class 6 student sees their class first', (tester) async {
      tallScreen(tester);
      await signUpIn('Class 6');
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const LibraryScreen()),
      );
      await settle(tester);
      expect(find.text('For Class 6'), findsOneWidget);
      expect(find.text('Ancient India'), findsOneWidget);
      expect(find.text('The Earth and Us'), findsOneWidget);
      expect(find.text('Living Together'), findsOneWidget);
      // History, Geography and Civics: 6 lessons each.
      expect(find.text('0 of 6 done'), findsNWidgets(3));
    });

    testWidgets('a College student gets picked courses, can explore', (
      tester,
    ) async {
      tallScreen(tester);
      await signUpIn('College');
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const LibraryScreen()),
      );
      await settle(tester);
      expect(find.text('For College'), findsOneWidget);
      expect(find.text('Politics in India since Independence'), findsOneWidget);
      expect(find.textContaining('lessons are on their way'), findsNothing);
      await tester.tap(find.text('Explore more'));
      await settle(tester);
      await scrollTo(tester, find.text('OTHER CLASSES'));
      expect(find.text('OTHER CLASSES'), findsOneWidget);
      await scrollTo(tester, find.text('Ancient India'));
      expect(find.text('Ancient India'), findsOneWidget);
    });

    testWidgets('searching opens the right lesson', (tester) async {
      tallScreen(tester);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const LibraryScreen()),
      );
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'vedas');
      await settle(tester);
      expect(find.text('The Vedic Age'), findsOneWidget);
      await tester.tap(find.text('The Vedic Age'));
      await settle(tester);
      expect(find.text('Lesson 3 of 6'), findsOneWidget);
    });

    testWidgets('Crisp shows key points; Full read shows the sections', (
      tester,
    ) async {
      tallScreen(tester);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const LessonScreen(index: 1)),
      );
      await settle(tester);
      expect(find.text('KEY POINTS'), findsOneWidget);
      expect(find.text('Well-planned towns'), findsNothing);

      await tester.tap(find.text('Full read'));
      await settle(tester);
      expect(find.text('KEY POINTS'), findsNothing);
      expect(find.text('Well-planned towns'), findsOneWidget);
      expect(preferFullRead, isTrue); // remembered for the next lesson

      await tester.tap(find.text('Crisp'));
      await settle(tester);
      expect(find.text('KEY POINTS'), findsOneWidget);
    });
  });

  // Lesson quizzes are being raised from 3 to 7 questions, course by
  // course. Add each finished course here.
  const sevenQuestionCourses = [
    'class5-evs',
    'class6-history-ancient-india',
    'class6-geography',
    'class6-civics',
    'class7-history',
    'class7-geography',
    'class7-civics',
    'class8-history',
    'class8-geography',
    'class8-civics',
    'class9-history',
    'class9-geography',
    'class9-civics',
    'class9-economics',
    'class10-history',
    'class10-civics',
    'class10-geography',
    'class10-economics',
    'class11-history',
    'class11-constitution',
    'class11-political-theory',
    'class11-physical-geography',
    'class11-india-geography',
    'class11-economic-development',
    'class12-history',
    'class12-world-politics',
    'class12-politics-india',
    'class12-human-geography',
    'class12-india-people-economy',
    'class12-macroeconomics',
    'gk-polity',
    'gk-medieval-india',
    'gk-modern-india',
    'gk-indian-geography',
    'gk-world-geography',
    'gk-indian-economy',
    'gk-world-sports',
    'bkj-culture-heritage',
    'bkj-great-indians',
    'bkj-states-symbols',
    'bkj-knowledge-science',
    'bkj-india-world',
    'bkj-sports-india',
    'bkj-economy-agriculture',
    'bkj-democracy',
    'bkj-environment',
    'bkj-languages-literature',
    'bkj-defence-security',
  ];

  test('finished courses have 7 quiz questions per lesson', () {
    for (final id in sevenQuestionCourses) {
      final course = builtInCourses.firstWhere((c) => c.id == id);
      for (final lesson in course.lessons) {
        expect(lesson.quiz, hasLength(7), reason: lesson.id);
        final questions = lesson.quiz.map((q) => q.question).toSet();
        expect(questions, hasLength(7), reason: '${lesson.id} repeats');
        for (final q in lesson.quiz) {
          expect(q.options.toSet(), hasLength(4), reason: q.question);
          expect(q.correctIndex, inInclusiveRange(0, 3));
        }
      }
    }
  });

  test('College, exam and non-student learners get real courses', () {
    for (final entry in learnerCourseIds.entries) {
      final picked = coursesForLearner(builtInCourses, entry.key);
      expect(picked, hasLength(entry.value.length), reason: entry.key);
      expect(picked.map((c) => c.id).toSet(), hasLength(picked.length));
    }
    // School classes still get their own class's courses.
    expect(
      coursesForLearner(
        builtInCourses,
        'Class 8',
      ).every((c) => c.studentClass == 'Class 8'),
      isTrue,
    );
    expect(coursesForLearner(builtInCourses, 'Class 8'), isNotEmpty);
  });
}
