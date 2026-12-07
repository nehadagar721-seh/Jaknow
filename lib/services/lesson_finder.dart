import '../data/lessons.dart';
import '../data/library.dart';

/// A lesson that matches a question, with where to find it.
class LessonMatch {
  const LessonMatch(this.course, this.index, this.score);

  final Course course;

  /// The lesson's place in [course]'s lessons.
  final int index;

  /// How well it matches (higher is better).
  final int score;

  Lesson get lesson => course.lessons[index];
}

/// Finds the lessons that best answer a question, for Boojho.
///
/// Works in English and Hindi: it compares the question's words with each
/// lesson's title (counts most), key points and "Remember" fact, and its
/// Full read sections. Everything happens on the phone, so it is free and
/// works offline. Boojho's AI then answers from the lessons it finds.
class LessonFinder {
  LessonFinder._();

  static List<Course>? _indexedCourses;
  static List<(Course, int, Map<String, int>)> _index = const [];

  /// Small words that don't tell questions apart.
  static const _ignore = {
    // English
    'what', 'when', 'where', 'which', 'who', 'whom', 'whose', 'why', 'how',
    'does', 'did', 'the', 'and', 'for', 'are', 'was', 'were', 'is', 'of',
    'in', 'on', 'to', 'a', 'an', 'do', 'we', 'you', 'me', 'my', 'it', 'its',
    'about', 'tell', 'with', 'from', 'that', 'this', 'there', 'their',
    'they', 'have', 'has', 'had', 'can', 'could', 'called', 'known', 'name',
    'many', 'much', 'please', 'explain', 'know', 'also', 'give', 'some',
    'mean', 'means', 'meaning', 'between', 'into', 'than', 'then', 'them',
    'these', 'those', 'will', 'would', 'should', 'been', 'being', 'very',
    'more', 'most', 'all', 'any', 'our', 'your', 'his', 'her', 'him', 'she',
    'he', 'be', 'by', 'as', 'at', 'or', 'not', 'so', 'if', 'us', 'i',
    'india', 'indian', 'boojho', 'kya', 'hai', 'kaun', 'kab', 'kahan',
    'kyon', 'kaise', 'ka', 'ki', 'ke', 'mein', 'se', 'ko', 'ne', 'tha',
    'thi',
    // Hindi
    'क्या', 'है', 'हैं', 'था', 'थी', 'थे', 'कौन', 'किस', 'किसने', 'किसे',
    'कब', 'कहाँ', 'कहां', 'कैसे', 'क्यों', 'का', 'की', 'के', 'में', 'से',
    'को', 'ने', 'और', 'एक', 'यह', 'वह', 'ये', 'वे', 'पर', 'लिए', 'होता',
    'होती', 'होते', 'बताओ', 'बताइए', 'बताएँ', 'मुझे', 'हम', 'तुम', 'आप',
    'इस', 'उस', 'कुछ', 'भी', 'तो', 'ही', 'नाम', 'कहते', 'कहा', 'जाता',
    'जाती', 'गया', 'गई', 'गए', 'भारत', 'भारतीय', 'बूझो',
  };

  /// The words of [text]: lowercase, no punctuation, Hindi kept whole.
  static List<String> words(String text) => text
      .toLowerCase()
      // मुग़ल = मुगल: the dot under a Hindi letter is often left out.
      .replaceAll('\u093C', '')
      .replaceAll('’', "'")
      .replaceAll(RegExp(r"'s\b"), '')
      .split(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true))
      .where((w) => w.length > 1 && !_ignore.contains(w))
      .toList();

  /// True if two words are the same, or one is the other plus a short
  /// ending (mughal / mughals, river / rivers, empire / empires).
  static bool _same(String a, String b) {
    if (a == b) return true;
    final (short, long) = a.length <= b.length ? (a, b) : (b, a);
    return short.length >= 4 &&
        long.length - short.length <= 3 &&
        long.startsWith(short);
  }

  /// Each lesson's words with a weight: title 6, key points and
  /// "Remember" 3, section headings 2, section text 1 (highest kept).
  static List<(Course, int, Map<String, int>)> _build(List<Course> courses) {
    final index = <(Course, int, Map<String, int>)>[];
    for (final course in courses) {
      for (var i = 0; i < course.lessons.length; i++) {
        final l = course.lessons[i];
        final weights = <String, int>{};
        void add(String text, int weight) {
          for (final w in words(text)) {
            if ((weights[w] ?? 0) < weight) weights[w] = weight;
          }
        }

        for (final s in l.sections) {
          add(s.text, 1);
          add(s.heading, 2);
        }
        add(l.keyPoints.join(' '), 3);
        add(l.remember, 3);
        add(l.title, 6);
        index.add((course, i, weights));
      }
    }
    return index;
  }

  /// The 1–[count] sentences of [lesson] that best answer [question]
  /// (from its key points, "Remember" and Full read), in lesson order.
  /// Used when the AI can't answer: better than the first key points.
  static String bestSentences(String question, Lesson lesson, {int count = 2}) {
    final asked = words(question).toSet().toList();
    final sentences = <String>[
      ...lesson.keyPoints,
      lesson.remember,
      for (final s in lesson.sections)
        ...s.text.split(RegExp(r'(?<=[.!?।])\s+')),
    ].map((t) => t.trim()).where((t) => t.isNotEmpty).toList();
    int score(String sentence) {
      final have = words(sentence);
      var hits = 0;
      for (final q in asked) {
        if (have.any((w) => _same(q, w))) hits++;
      }
      return hits;
    }

    final scored = [
      for (var i = 0; i < sentences.length; i++) (i, score(sentences[i])),
    ];
    final best = scored.where((e) => e.$2 > 0).toList()
      ..sort(
        (a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : a.$1.compareTo(b.$1),
      );
    final picked =
        (best.isEmpty ? scored.take(count) : best.take(count))
            .map((e) => e.$1)
            .toSet()
            .toList()
          ..sort();
    return [for (final i in picked) sentences[i]].join(' ');
  }

  /// The best [limit] lessons for [question], best first. Empty if no
  /// lesson matches well enough (Boojho then says he doesn't know).
  static List<LessonMatch> find(
    String question,
    List<Course> courses, {
    int limit = 3,
  }) {
    if (!identical(courses, _indexedCourses)) {
      _index = _build(courses);
      _indexedCourses = courses;
    }
    final asked = words(question).toSet().toList();
    if (asked.isEmpty) return const [];

    final matches = <LessonMatch>[];
    for (final (course, i, weights) in _index) {
      var score = 0;
      var hits = 0;
      var strong = false;
      for (final q in asked) {
        var best = weights[q] ?? 0;
        if (best == 0) {
          for (final e in weights.entries) {
            if (e.value > best && _same(q, e.key)) best = e.value;
          }
        }
        if (best > 0) {
          hits++;
          score += best;
          if (best >= 3) strong = true;
        }
      }
      // Good enough: an important word (in the title, key points or
      // "Remember") and most of the question's words (or 3 of them).
      final enough = strong && (hits * 2 > asked.length || hits >= 3);
      if (enough) matches.add(LessonMatch(course, i, score * 10 + hits));
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches.take(limit).toList();
  }
}
