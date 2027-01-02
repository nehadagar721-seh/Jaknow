// Picks questions for the daily GK posts (promo/daily) from the GK and
// Bharat Ko Jano courses, in English and Hindi, and writes them as JSON.
// Run from the project folder (it needs Flutter, so not dart run):
//   flutter test tool/gk_posts_export.dart
// Then: node tool/gk_posts_draw.js   (draws the pictures)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:jaknow/data/hindi/hindi_content.dart';
import 'package:jaknow/data/library.dart';
import 'package:jaknow/data/quiz_questions.dart';

const days = 30;

bool _good(QuizQuestion q, QuizQuestion h) {
  final text = '${q.question} ${q.options.join(' ')}'.toLowerCase();
  if (text.contains('lesson') || text.contains('above') || text.contains('these')) {
    return false;
  }
  if (q.question.length > 95 || h.question.length > 110) return false;
  if ([...q.options, ...h.options].any((o) => o.length > 32)) return false;
  if (q.explanation.length > 170 || h.explanation.length > 200) return false;
  return true;
}

void main() {
  final courses = builtInCourses
      .where((c) => c.id.startsWith('gk-') || c.id.startsWith('bkj-'))
      .toList();
  // One list of good questions per course, then take them in turn so the
  // posts mix subjects.
  final rnd = Random(2027);
  final pools = <List<Map<String, Object>>>[];
  for (final c in courses) {
    final pool = <Map<String, Object>>[];
    for (final l in c.lessons) {
      final hl = hindiLessons[l.id];
      if (hl == null) continue;
      for (var i = 0; i < l.quiz.length; i++) {
        final q = l.quiz[i], h = hl.quiz[i];
        if (!_good(q, h)) continue;
        pool.add({
          'course': c.title,
          'topic': l.topic,
          'en': [q.question, q.options, q.correctIndex, q.explanation],
          'hi': [h.question, h.options, h.correctIndex, h.explanation],
        });
      }
    }
    pool.shuffle(rnd);
    if (pool.isNotEmpty) pools.add(pool);
  }
  pools.shuffle(rnd);
  final picked = <Map<String, Object>>[];
  for (var i = 0; picked.length < days; i++) {
    final pool = pools[i % pools.length];
    final n = i ~/ pools.length;
    if (n < pool.length) picked.add(pool[n]);
  }
  File('promo/daily/questions.json')
      .writeAsStringSync(const JsonEncoder.withIndent(' ').convert(picked));
  stdout.writeln('${picked.length} questions written');
}
