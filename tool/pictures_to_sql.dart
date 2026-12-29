// Makes supabase/pictures_content.sql from the pictures built into the app
// (lib/data/picture_quiz.dart). Their image_path is NULL: the app shows its
// own copy of the picture. Pictures added later (only on the server) are
// not touched.
//
// Run from the project folder:
//   flutter test tool/pictures_to_sql.dart   (it needs Flutter, so not dart run)
// Then run supabase/pictures_content.sql in Supabase, or ask Claude to.
// Safe to run again: rows are added or updated.

import 'dart:io';

import 'package:jaknow/data/picture_quiz.dart';

void main() {
  final out = StringBuffer()
    ..writeln(
      '-- Built-in picture questions. MADE BY tool/pictures_to_sql.dart:',
    )
    ..writeln('-- do not edit by hand.')
    ..writeln('begin;');
  for (var s = 0; s < pictureSets.length; s++) {
    final set = pictureSets[s];
    out.writeln(
      'insert into public.picture_sets (id, title, title_hi, emoji, sort) '
      'values (${_t(set.id)}, ${_t(set.title)}, ${_t(set.titleHi)}, '
      '${_t(set.emoji)}, ${s * 10}) on conflict (id) do update set '
      'title = excluded.title, title_hi = excluded.title_hi, '
      'emoji = excluded.emoji, sort = excluded.sort;',
    );
    for (final p in set.puzzles) {
      out.writeln(
        'insert into public.picture_questions (key, set_id, question, options, '
        'explanation, question_hi, options_hi, explanation_hi, credit, '
        'image_path, added_on) values (${_t(p.key)}, ${_t(set.id)}, '
        '${_t(p.question)}, ${_a(p.options)}, ${_t(p.explanation)}, '
        '${_t(p.questionHi)}, ${_a(p.optionsHi)}, ${_t(p.explanationHi)}, '
        "${_t(p.credit)}, null, '2026-01-01') on conflict (key) do update set "
        'set_id = excluded.set_id, question = excluded.question, '
        'options = excluded.options, explanation = excluded.explanation, '
        'question_hi = excluded.question_hi, options_hi = excluded.options_hi, '
        'explanation_hi = excluded.explanation_hi, credit = excluded.credit;',
      );
    }
  }
  out.writeln('commit;');
  File('supabase/pictures_content.sql').writeAsStringSync(out.toString());
  stdout.writeln('Wrote supabase/pictures_content.sql');
}

String _t(String s) => "'${s.replaceAll("'", "''")}'";
String _a(List<String> l) => 'array[${l.map(_t).join(', ')}]';
