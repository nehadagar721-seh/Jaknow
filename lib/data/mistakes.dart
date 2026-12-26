import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'quiz_questions.dart';

/// MY MISTAKES: every quiz question answered wrong is kept on the phone
/// (the whole question, so it still works if lessons change); answering it
/// right later, anywhere, takes it out again. Home shows "📝 My mistakes"
/// while there are any.
class MistakeBook {
  MistakeBook._();

  static const _key = 'my_mistakes';

  /// At most this many are kept; the oldest go first.
  static const maxKept = 100;

  /// A round of "My mistakes" has at most this many questions.
  static const roundSize = 10;

  /// How many mistakes are waiting to be fixed (Home listens to it).
  static final ValueNotifier<int> count = ValueNotifier(0);

  /// Kept in memory too, so tests (and phones where saving fails) work.
  static List<Map<String, dynamic>>? _cache;

  static Future<List<Map<String, dynamic>>> _load() async {
    if (_cache != null) return _cache!;
    var list = <Map<String, dynamic>>[];
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        list = [
          for (final item in jsonDecode(raw) as List)
            Map<String, dynamic>.from(item as Map),
        ];
      }
    } catch (_) {}
    _cache = list;
    count.value = list.length;
    return list;
  }

  static Future<void> _save(List<Map<String, dynamic>> list) async {
    _cache = list;
    count.value = list.length;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(list));
    } catch (_) {}
  }

  /// Reads the saved mistakes (Home calls it when it opens).
  static Future<int> load() async => (await _load()).length;

  /// Forgets everything (tests).
  @visibleForTesting
  static void reset() {
    _cache = null;
    count.value = 0;
  }

  static Map<String, dynamic> _toJson(QuizQuestion q) => {
    'topic': q.topic,
    'question': q.question,
    'options': q.options,
    'correct': q.correctIndex,
    'explanation': q.explanation,
    if (q.image != null) 'image': q.image,
    if (q.imageCredit != null) 'credit': q.imageCredit,
  };

  static QuizQuestion _fromJson(Map<String, dynamic> m) => QuizQuestion(
    topic: m['topic'] as String,
    question: m['question'] as String,
    options: [for (final o in m['options'] as List) o as String],
    correctIndex: m['correct'] as int,
    explanation: m['explanation'] as String,
    image: m['image'] as String?,
    imageCredit: m['credit'] as String?,
  );

  /// Two questions are the same if the question and the right answer are.
  /// (Answers are shuffled in some quizzes, so their order can differ.)
  static bool _same(Map<String, dynamic> m, QuizQuestion q) =>
      m['question'] == q.question &&
      (m['options'] as List)[m['correct'] as int] == q.correctAnswer &&
      m['image'] == q.image;

  /// Called by the quiz after every answer.
  static Future<void> answered(QuizQuestion q, {required bool right}) async {
    final list = await _load();
    final at = list.indexWhere((m) => _same(m, q));
    if (right) {
      if (at < 0) return;
      list.removeAt(at); // fixed!
    } else {
      if (at >= 0) list.removeAt(at); // move it to the end (newest)
      list.add(_toJson(q));
      while (list.length > maxKept) {
        list.removeAt(0);
      }
    }
    await _save(list);
  }

  /// Questions for one round: up to [roundSize], oldest mistakes first
  /// (they have waited longest), in a mixed-up order.
  static Future<List<QuizQuestion>> round({Random? random}) async {
    final list = await _load();
    final picked = [for (final m in list.take(roundSize)) _fromJson(m)];
    picked.shuffle(random ?? Random());
    return picked;
  }
}
