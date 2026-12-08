// Picture quiz questions. Made by a script from the Wikimedia Commons
// photos in assets/pictures/ (each photo's credit and licence is kept
// with its question and shown under the picture).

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
  });
  final String key;
  final String credit;
  final String question;
  final List<String> options;
  final String explanation;
  final String questionHi;
  final List<String> optionsHi;
  final String explanationHi;

  String get image => 'assets/pictures/$key.jpg';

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

  /// The questions in a new order, with the answers shuffled.
  List<QuizQuestion> quiz([Random? random]) {
    final r = random ?? Random();
    final list = [for (final p in puzzles) p.toQuestion(title)]..shuffle(r);
    return [for (final q in list) shuffleAnswers(q, r)];
  }
}

const pictureSets = <PictureSet>[
  PictureSet(
    id: 'monuments',
    title: 'Monuments of India',
    titleHi: 'भारत के स्मारक',
    emoji: '🕌',
    puzzles: [
      PicturePuzzle(
        key: 'taj_mahal',
        credit: 'Photo: Yann; edited by King of Hearts, CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'Taj Mahal',
          'Humayun\'s Tomb',
          'Bibi Ka Maqbara',
          'Jama Masjid',
        ],
        explanation: 'The Taj Mahal in Agra was built by Shah Jahan in memory of his wife Mumtaz Mahal. It is made of white marble.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'ताजमहल',
          'हुमायूँ का मक़बरा',
          'बीबी का मक़बरा',
          'जामा मस्जिद',
        ],
        explanationHi: 'आगरा का ताजमहल शाहजहाँ ने अपनी पत्नी मुमताज़ महल की याद में बनवाया था। यह सफ़ेद संगमरमर से बना है।',
      ),
      PicturePuzzle(
        key: 'india_gate',
        credit: 'Photo: Nikhilb239, CC BY-SA 4.0, Wikimedia Commons',
        question: 'Which monument is this?',
        options: [
          'India Gate',
          'Gateway of India',
          'Buland Darwaza',
          'Rumi Darwaza',
        ],
        explanation: 'India Gate in New Delhi is a war memorial for Indian soldiers who died in the First World War.',
        questionHi: 'यह कौन-सा स्मारक है?',
        optionsHi: [
          'इंडिया गेट',
          'गेटवे ऑफ़ इंडिया',
          'बुलंद दरवाज़ा',
          'रूमी दरवाज़ा',
        ],
        explanationHi: 'नई दिल्ली का इंडिया गेट पहले विश्व युद्ध में शहीद हुए भारतीय सैनिकों की याद में बना युद्ध स्मारक है।',
      ),
    ],
  ),
];
