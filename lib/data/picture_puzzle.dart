// The picture-quiz building blocks. The built-in pictures are listed in
// picture_quiz.dart (made by a script); more come from the server
// (Backend.fetchPictureSets, supabase/pictures.sql).

import 'dart:math';

import '../l10n/language.dart';
import 'daily_quiz.dart';
import 'quiz_questions.dart';

/// One picture and its question in English and Hindi. The right answer
/// is always the FIRST option here; the quiz shuffles them.
class PicturePuzzle {
  const PicturePuzzle({
    required this.key,
    required this.credit,
    required this.question,
    required this.options,
    required this.explanation,
    required this.questionHi,
    required this.optionsHi,
    required this.explanationHi,
    this.imageUrl,
    this.addedOn,
  });
  final String key;
  final String credit;
  final String question;
  final List<String> options;
  final String explanation;
  final String questionHi;
  final List<String> optionsHi;
  final String explanationHi;

  /// Where the server keeps the photo; null = the app's own copy.
  final String? imageUrl;

  /// When the picture was added on the server (null = built in).
  final DateTime? addedOn;

  String get image => imageUrl ?? 'assets/pictures/$key.jpg';

  /// Added in the last [freshDays] days: comes up more often.
  bool isFresh(DateTime today) {
    final added = addedOn;
    return added != null && today.difference(added).inDays < freshDays;
  }

  static const int freshDays = 30;

  /// The question in the app's language (right answer first).
  QuizQuestion toQuestion(String topic) => QuizQuestion(
    topic: topic,
    question: Language.isHindi ? questionHi : question,
    options: Language.isHindi ? optionsHi : options,
    correctIndex: 0,
    explanation: Language.isHindi ? explanationHi : explanation,
    image: image,
    imageCredit: credit,
  );
}

/// A group of picture questions (one card on the Pictures screen).
class PictureSet {
  const PictureSet({
    required this.id,
    required this.title,
    required this.titleHi,
    required this.emoji,
    required this.puzzles,
  });
  final String id;
  final String title;
  final String titleHi;
  final String emoji;
  final List<PicturePuzzle> puzzles;

  String get name => Language.isHindi ? titleHi : title;

  /// The first picture, shown on the set's card.
  String get cover => puzzles.first.image;

  /// The questions in a new order (new pictures usually first), with the
  /// answers shuffled.
  List<QuizQuestion> quiz([Random? random, DateTime? today]) {
    final r = random ?? Random();
    final list = [
      for (final p in freshFirst(puzzles, r, today)) p.toQuestion(title),
    ];
    return [for (final q in list) shuffleAnswers(q, r)];
  }
}

/// [items] in a random order where pictures added in the last 30 days are
/// [freshWeight] times as likely to come early, so new pictures are seen
/// often and old ones less. [puzzleOf] finds each item's picture.
List<T> freshFirst<T>(
  List<T> items,
  Random random, [
  DateTime? today,
  PicturePuzzle Function(T item)? puzzleOf,
]) {
  final now = today ?? DateTime.now();
  PicturePuzzle of(T item) => puzzleOf?.call(item) ?? item as PicturePuzzle;
  // Weighted shuffle: each item gets random^(1/weight); biggest first.
  final keyed = [
    for (final item in items)
      (
        item,
        pow(random.nextDouble(), 1 / (of(item).isFresh(now) ? freshWeight : 1)),
      ),
  ]..sort((a, b) => b.$2.compareTo(a.$2));
  return [for (final (item, _) in keyed) item];
}

const int freshWeight = 3;
