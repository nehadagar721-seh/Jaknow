import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/l10n/hindi.dart';
import 'package:jaknow/services/boojho_voice.dart';

void main() {
  const intro =
      'Namaste! I’m Boojho, your guide at JaKnow. Every day I’ll '
      'quiz you, share the news and teach you something new.';

  test('the Welcome intro plays from its recording', () {
    expect(BoojhoVoice.recordingFor(intro, 'en'), 'assets/voice/en/intro.mp3');
    expect(
      BoojhoVoice.recordingFor(hindiWords[intro]!, 'hi'),
      'assets/voice/hi/intro.mp3',
    );
  });

  test('"Read first" plays from its recording when a lesson opens', () {
    expect(
      BoojhoVoice.recordingFor('Read first', 'en'),
      'assets/voice/en/read_first.mp3',
    );
    expect(
      BoojhoVoice.recordingFor('पहले पढ़ो', 'hi'),
      'assets/voice/hi/read_first.mp3',
    );
  });

  test('each recorded line is still said by its screen', () {
    // If a screen's words change, its recording must be made again.
    const screens = {
      'intro': 'lib/screens/welcome_screen.dart',
      'read_first': 'lib/screens/lesson_screen.dart',
      'ready_go': 'lib/screens/speed_round_screen.dart',
      'paheli_time': 'lib/screens/paheli_screen.dart',
      'everyday_pahelis': 'lib/screens/paheli_screen.dart',
      'full_marks': 'lib/screens/quiz_mix_screen.dart',
      'correct': 'lib/screens/quiz_screen.dart',
      'not_quite': 'lib/screens/quiz_screen.dart',
      'lesson_complete': 'lib/screens/quiz_results_screen.dart',
      'try_another_set': 'lib/screens/quiz_results_screen.dart',
      'ready_next_lesson': 'lib/screens/quiz_results_screen.dart',
      'come_back_tomorrow': 'lib/screens/quiz_results_screen.dart',
      'perfect_score': 'lib/screens/quiz_results_screen.dart',
      'well_done': 'lib/screens/quiz_results_screen.dart',
      'good_effort': 'lib/screens/quiz_results_screen.dart',
      'every_mistake': 'lib/screens/quiz_results_screen.dart',
      'new_best': 'lib/screens/map_game_screen.dart',
      'again_states': 'lib/screens/map_game_screen.dart',
      'again_mix': 'lib/screens/quiz_mix_screen.dart',
      'again_beat_best': 'lib/screens/speed_round_screen.dart',
      'again_puzzles': 'lib/screens/who_am_i_screen.dart',
      'start_streak': 'lib/screens/home_screen.dart',
      'lesson_done': 'lib/screens/lesson_screen.dart',
      'boojh_liya': 'lib/screens/paheli_screen.dart',
      'almost': 'lib/screens/paheli_screen.dart',
    };
    expect(screens.keys.toSet(), BoojhoVoice.recordedLines.keys.toSet());
    for (final line in screens.entries) {
      // Join the screen's split strings ('...' '...') back together.
      final code = File(line.value)
          .readAsStringSync()
          .replaceAll(RegExp(r"'\s*\n\s*'"), '');
      expect(
        code.contains(BoojhoVoice.recordedLines[line.key]!),
        isTrue,
        reason: '${line.key} not found in ${line.value}',
      );
    }
  });

  test('a reaction plays from its recording, the rest uses the phone', () {
    final english = BoojhoVoice.sentences(
      'Not quite. The answer is Delhi. The Red Fort is in Delhi.',
    );
    expect(english.map((s) => BoojhoVoice.recordingFor(s, 'en')), [
      'assets/voice/en/not_quite.mp3',
      null,
      null,
    ]);
    final hindi = BoojhoVoice.sentences(
      hindiWords['Not quite. The answer is {answer}.']!.replaceAll(
        '{answer}',
        'दिल्ली',
      ),
    );
    expect(hindi.map((s) => BoojhoVoice.recordingFor(s, 'hi')), [
      'assets/voice/hi/not_quite.mp3',
      null,
    ]);
    // A paheli answer: "Boojh liya!" plays, the answer + fact don't.
    expect(
      BoojhoVoice.sentences('Boojh liya! 🎉 It’s a coconut.')
          .map((s) => BoojhoVoice.recordingFor(s, 'en')),
      ['assets/voice/en/boojh_liya.mp3', null],
    );
    expect(
      BoojhoVoice.recordingFor('Correct!', 'en'),
      'assets/voice/en/correct.mp3',
    );
  });

  test('lines without a recording use text-to-speech', () {
    expect(BoojhoVoice.recordingFor('Read the lesson', 'en'), isNull);
    // English text while the app is Hindi: no Hindi recording of it.
    expect(BoojhoVoice.recordingFor(intro, 'hi'), isNull);
  });

  test('every recorded line has Hindi and both sound files', () {
    for (final line in BoojhoVoice.recordedLines.entries) {
      final hindi =
          BoojhoVoice.recordedHindi[line.key] ?? hindiWords[line.value];
      expect(hindi, isNotNull, reason: line.key);
      // A one-sentence line (a reaction like "Correct!") is found sentence
      // by sentence inside longer lines, so its Hindi must be one sentence
      // too. Longer lines (the intro) are only matched whole.
      expect(
        BoojhoVoice.sentences(hindi!).length,
        BoojhoVoice.sentences(line.value).length,
        reason: line.key,
      );
      for (final language in ['en', 'hi']) {
        final file = File('assets/voice/$language/${line.key}.mp3');
        expect(file.existsSync(), isTrue, reason: file.path);
      }
    }
  });
}
