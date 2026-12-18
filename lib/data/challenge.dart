import 'dart:math';

import 'daily_quiz.dart';
import 'hindi/hindi_content.dart';
import 'library.dart';
import 'quiz_questions.dart';

/// ⚔️ CHALLENGE A FRIEND, with no server: the challenge CODE holds which
/// questions were played (a seed) plus the score and time. The friend types
/// the code and gets the very same questions, in the same order.

/// Questions per challenge.
const int challengeSize = 10;

/// Times are capped here so they fit in the code.
const int challengeMaxSeconds = 999;

/// The seed is a number from 0 to this (24 bits).
const int _seeds = 16777216;

/// Where the questions come from: the General Knowledge and Bharat Ko Jano
/// courses, which are finished, so the same seed keeps giving the same
/// questions. NEVER reorder this list (old codes would change questions);
/// new courses go at the end.
const List<String> challengeCourseIds = [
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

/// Crockford's letters: no I, L, O or U, so codes are easy to type.
const String _letters = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

class Challenge {
  const Challenge({
    required this.seed,
    required this.score,
    required this.seconds,
  });

  /// A new challenge with random questions (score and time come later).
  factory Challenge.random([Random? random]) => Challenge(
    seed: (random ?? Random()).nextInt(_seeds),
    score: 0,
    seconds: 0,
  );

  /// Picks the questions.
  final int seed;

  /// Right answers, 0 to [challengeSize].
  final int score;

  /// How long the player took.
  final int seconds;

  Challenge withResult(int score, int seconds) => Challenge(
    seed: seed,
    score: score.clamp(0, challengeSize),
    seconds: seconds.clamp(0, challengeMaxSeconds),
  );

  /// e.g. "4F7Q-92KD-X": 8 letters for the numbers, then 1 check letter
  /// that catches typing mistakes. (Plain sums, not bit shifts, so it also
  /// works when the app runs in a web browser.)
  String get code {
    var value = (seed * 16 + score) * 1024 + seconds;
    final digits = <int>[];
    for (var i = 0; i < 8; i++) {
      digits.insert(0, value % 32);
      value ~/= 32;
    }
    final letters = [for (final d in digits) _letters[d]].join();
    final check = _letters[_check(digits)];
    return '${letters.substring(0, 4)}-${letters.substring(4)}-$check';
  }

  static int _check(List<int> digits) {
    var sum = 0;
    for (var i = 0; i < digits.length; i++) {
      sum += digits[i] * (i + 3);
    }
    return sum % 32;
  }

  /// Reads a typed code (spaces, dashes and small letters are fine).
  /// Null if it isn't a real code.
  static Challenge? fromCode(String text) {
    final clean = text
        .toUpperCase()
        .replaceAll('O', '0')
        .replaceAll(RegExp('[IL]'), '1')
        .replaceAll(RegExp('[^0-9A-Z]'), '');
    if (clean.length != 9) return null;
    final digits = <int>[];
    for (final ch in clean.split('')) {
      final d = _letters.indexOf(ch);
      if (d < 0) return null;
      digits.add(d);
    }
    final check = digits.removeLast();
    if (_check(digits) != check) return null;
    var value = 0;
    for (final d in digits) {
      value = value * 32 + d;
    }
    final seconds = value % 1024;
    value ~/= 1024;
    final score = value % 16;
    final seed = value ~/ 16;
    if (score > challengeSize || seconds > challengeMaxSeconds) return null;
    if (seed >= _seeds) return null;
    return Challenge(seed: seed, score: score, seconds: seconds);
  }
}

/// The challenge's questions, answers shuffled. The same [seed] always gives
/// the same questions, in English or Hindi (the Hindi lessons have the same
/// questions in the same places).
List<QuizQuestion> challengeQuestions(int seed, {List<Course>? courses}) {
  final all = courses ?? coursesInLanguage(builtInCourses);
  final pool = <QuizQuestion>[];
  for (final id in challengeCourseIds) {
    final course = all.where((c) => c.id == id).firstOrNull;
    if (course == null) continue;
    for (final lesson in course.lessons) {
      pool.addAll(lesson.quiz);
    }
  }
  if (pool.isEmpty) pool.addAll(quizForLevel('Beginner'));
  final random = Random(seed);
  final picked = <int>{};
  while (picked.length < min(challengeSize, pool.length)) {
    picked.add(random.nextInt(pool.length));
  }
  return [for (final i in picked) shuffleAnswers(pool[i], random)];
}

/// Who won: 1 = me, -1 = my friend, 0 = a tie. More right answers wins;
/// with the same score, the faster one wins.
int challengeWinner({
  required int myScore,
  required int mySeconds,
  required int theirScore,
  required int theirSeconds,
}) {
  if (myScore != theirScore) return myScore > theirScore ? 1 : -1;
  if (mySeconds != theirSeconds) return mySeconds < theirSeconds ? 1 : -1;
  return 0;
}
