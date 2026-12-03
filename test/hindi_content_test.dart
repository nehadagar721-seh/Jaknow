import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/data/hindi/hindi_content.dart';
import 'package:jaknow/data/lessons.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/l10n/language.dart';

void main() {
  final english = {
    for (final c in builtInCourses)
      for (final l in c.lessons) l.id: l,
  };

  tearDown(() => Language.current.value = 'en');

  test('every Hindi lesson matches its English lesson', () {
    expect(hindiLessons, isNotEmpty);
    hindiLessons.forEach((id, hi) {
      final en = english[id];
      expect(en, isNotNull, reason: 'no English lesson $id');
      expect(hi.topic, en!.topic, reason: id);
      expect(hi.sections.length, en.sections.length, reason: id);
      expect(hi.keyPoints.length, en.keyPoints.length, reason: id);
      expect(hi.quiz.length, en.quiz.length, reason: id);
      for (var i = 0; i < hi.quiz.length; i++) {
        // Same right answer, so scores stay the same in both languages.
        expect(
          hi.quiz[i].correctIndex,
          en.quiz[i].correctIndex,
          reason: '$id question ${i + 1}',
        );
        expect(hi.quiz[i].options.toSet(), hasLength(4));
      }
      expect(hi.remember, isNotEmpty);
    });
  });

  test('translated courses have a Hindi title', () {
    for (final id in hindiCourseText.keys) {
      expect(builtInCourses.any((c) => c.id == id), isTrue, reason: id);
    }
  });

  test('in Hindi, translated lessons are swapped in; others stay', () {
    final polity = builtInCourses.firstWhere((c) => c.id == 'gk-polity');
    // Every built-in course is translated now, so make an untranslated one
    // (a new id, as a future course would have) to check the fallback.
    final other = Course(
      id: 'not-translated-yet',
      title: polity.title,
      subject: polity.subject,
      section: polity.section,
      lessons: [
        for (final l in polity.lessons.take(1))
          Lesson(
            id: 'not-translated-yet-1',
            topic: l.topic,
            unit: l.unit,
            title: l.title,
            boojhoIntro: l.boojhoIntro,
            keyPoints: l.keyPoints,
            remember: l.remember,
            quiz: l.quiz,
          ),
      ],
    );
    expect(courseInLanguage(polity).title, 'Indian Polity');

    Language.current.value = 'hi';
    final hiPolity = courseInLanguage(polity);
    expect(hiPolity.title, 'भारतीय राजव्यवस्था');
    expect(hiPolity.lessons.first.title, 'संविधान का निर्माण');
    expect(hiPolity.lessons.map((l) => l.id), polity.lessons.map((l) => l.id));
    // A course without a translation is unchanged.
    expect(
      courseInLanguage(other).lessons.first.title,
      other.lessons.first.title,
    );
  });
}
