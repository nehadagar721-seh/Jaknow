// Prints one course as JSON (used to prepare translations).
import 'dart:convert';
import 'dart:io';

import 'package:jaknow/data/library.dart';

void main(List<String> args) {
  final c = builtInCourses.firstWhere((c) => c.id == args.first);
  final out = {
    'id': c.id,
    'title': c.title,
    'description': c.description,
    'lessons': [
      for (final l in c.lessons)
        {
          'id': l.id,
          'topic': l.topic,
          'unit': l.unit,
          'title': l.title,
          'intro': l.boojhoIntro,
          'keys': l.keyPoints,
          'remember': l.remember,
          'sections': [
            for (final s in l.sections) [s.heading, s.text],
          ],
          'quiz': [
            for (final q in l.quiz)
              [q.question, q.options, q.correctIndex, q.explanation],
          ],
        },
    ],
  };
  File(args[1]).writeAsStringSync(
    const JsonEncoder.withIndent(' ').convert(out),
  );
}
