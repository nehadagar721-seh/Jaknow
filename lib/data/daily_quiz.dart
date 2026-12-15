import 'dart:math';

import 'lessons.dart';
import 'library.dart';
import 'picture_quiz.dart';
import 'quiz_questions.dart';

/// Today's date in India. The server also uses India dates for streaks.
DateTime indiaToday([DateTime? now]) {
  final t = (now ?? DateTime.now()).toUtc().add(
    const Duration(hours: 5, minutes: 30),
  );
  return DateTime.utc(t.year, t.month, t.day);
}

/// Today's quiz: [count] questions picked from the Library's lessons.
///
/// - The same all day (so everyone's score is fair), new every day.
/// - Matched to the student: Beginner → their class's courses,
///   Intermediate → their class + General Knowledge,
///   Exam ready → General Knowledge first.
/// - [count] is the student's daily goal (5, 10 or 15 questions).
/// - One question per lesson first, so a quiz covers different topics;
///   only if there are fewer lessons than [count], a second (different)
///   question from the same lessons.
///
/// - [pictures] of the questions are picture questions ("Which monument
///   is this?", from the Pictures tab), also the same all day. They take
///   the place of text questions, so the quiz still has [count] questions.
///
/// Falls back to the sample questions in quiz_questions.dart if the
/// Library has no lessons for the student.
List<QuizQuestion> dailyQuiz({
  required List<Course> courses,
  required String level,
  String studentClass = '',
  DateTime? day,
  int count = 5,
  int pictures = 0,
  List<PictureSet> sets = pictureSets,
}) {
  final date = day ?? indiaToday();
  final lessons = _lessonsFor(courses, level, studentClass);
  if (lessons.isEmpty) return quizForLevel(level);

  // A seed made from the date and level: same numbers all day.
  final seed =
      (date.year * 10000 + date.month * 100 + date.day) * 31 +
      level.codeUnits.fold<int>(0, (a, b) => a + b);
  final random = Random(seed);
  lessons.shuffle(random);
  // Each lesson's questions in a random order: round 1 takes the first
  // question of every lesson, round 2 the second, and so on.
  final decks = [
    for (final l in lessons) [...l.quiz]..shuffle(random),
  ];
  final picked = <QuizQuestion>[];
  for (var round = 0; picked.length < count; round++) {
    var added = false;
    for (final deck in decks) {
      if (picked.length == count) break;
      if (round < deck.length) {
        picked.add(deck[round]);
        added = true;
      }
    }
    if (!added) break; // every question of every lesson is used up
  }
  return _withPictures(picked, pictures, sets, random, date);
}

/// How many picture questions the daily quiz has for a daily goal:
/// 1 for 5 questions, 2 for 10 or 15.
int picturesForGoal(int count) => count >= 10 ? 2 : 1;

/// [quiz] with its last [n] questions swapped for picture questions, put
/// in at spread-out places (never first, so the quiz starts as usual).
List<QuizQuestion> _withPictures(
  List<QuizQuestion> quiz,
  int n,
  List<PictureSet> sets,
  Random random,
  DateTime today,
) {
  // New pictures (last 30 days) are more likely to be picked.
  final all = freshFirst(
    [
      for (final set in sets)
        for (final p in set.puzzles) (p, set.title),
    ],
    random,
    today,
    (item) => item.$1,
  );
  n = min(n, min(all.length, quiz.length - 1));
  if (n <= 0) return quiz;
  final result = quiz.sublist(0, quiz.length - n);
  for (var i = 0; i < n; i++) {
    final (puzzle, topic) = all[i];
    final question = shuffleAnswers(puzzle.toQuestion(topic), random);
    // e.g. 5 questions, 1 picture → 3rd; 10 questions, 2 pictures → 4th, 7th.
    final at = min(result.length, (quiz.length * (i + 1)) ~/ (n + 1));
    result.insert(at, question);
  }
  return result;
}

/// The lessons a student's questions come from: Beginner → their class's
/// courses, Intermediate → their class + General Knowledge, Exam ready →
/// General Knowledge first. Only lessons that have a quiz.
List<Lesson> _lessonsFor(
  List<Course> courses,
  String level,
  String studentClass,
) {
  final mine = coursesForLearner(courses, studentClass);
  final classCourses = [
    for (final c in courses)
      if (c.section == CourseSection.forClass) c,
  ];
  final gk = [
    for (final c in courses)
      if (c.section == CourseSection.explore) c,
  ];
  final pool = switch (level) {
    'Beginner' =>
      mine.isNotEmpty
          ? mine
          : [
              for (final c in classCourses)
                if (_classNumber(c.studentClass) <= 8) c,
            ],
    'Exam ready' => [...gk, ...mine],
    _ => mine.isNotEmpty ? [...mine, ...gk] : [...classCourses, ...gk],
  };
  final seen = <String>{}; // a course can be in two lists: count it once
  return [
    for (final c in pool)
      if (seen.add(c.id))
        for (final l in c.lessons)
          if (l.quiz.isNotEmpty) l,
  ];
}

/// Questions for a 60-second speed round: every quiz question from the
/// student's lessons, in a new random order each round, with the answers
/// A–D shuffled too.
List<QuizQuestion> speedRoundQuestions({
  required List<Course> courses,
  required String level,
  String studentClass = '',
  Random? random,
}) {
  final r = random ?? Random();
  final lessons = _lessonsFor(courses, level, studentClass);
  final all = lessons.isEmpty
      ? [...quizForLevel(level)]
      : [for (final l in lessons) ...l.quiz];
  all.shuffle(r);
  return [for (final q in all) shuffleAnswers(q, r)];
}

/// The same question with its four answers in a random order.
QuizQuestion shuffleAnswers(QuizQuestion q, Random r) {
  final order = [for (var i = 0; i < q.options.length; i++) i]..shuffle(r);
  return QuizQuestion(
    topic: q.topic,
    question: q.question,
    options: [for (final i in order) q.options[i]],
    correctIndex: order.indexOf(q.correctIndex),
    explanation: q.explanation,
    image: q.image,
    imageCredit: q.imageCredit,
  );
}

/// 'Class 7' → 7. Anything else (College, exams…) → 99.
int _classNumber(String studentClass) =>
    int.tryParse(studentClass.replaceAll(RegExp(r'[^0-9]'), '')) ?? 99;
