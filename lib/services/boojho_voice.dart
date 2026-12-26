import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/hindi.dart';
import '../l10n/language.dart';

/// Boojho's voice. Uses the device's built-in text-to-speech to read
/// text out loud.
///
/// There is only one voice for the whole app, shared by every screen:
///   BoojhoVoice.instance.say('Hello!');     // Boojho talks by himself
///   BoojhoVoice.instance.sayNow('Hello!');  // the user tapped 🔊
///
/// [talksByHimself] is the user's setting (Profile → Study settings): when
/// it's off, [say] stays quiet and only [sayNow] speaks.
///
/// Some fixed lines (the Welcome intro…) were recorded once in Boojho's
/// ElevenLabs voice: see [recordedLines]. Those play from sound files in
/// `assets/voice/<language>/`; everything else uses text-to-speech.
///
/// Screens can listen to [isSpeaking] (to move Boojho's mouth) and
/// [isMuted] (to show the right speaker icon).
class BoojhoVoice {
  BoojhoVoice._();

  static final BoojhoVoice instance = BoojhoVoice._();

  /// True while Boojho's voice is actually playing.
  final ValueNotifier<bool> isSpeaking = ValueNotifier(false);

  /// How high Boojho's voice is (1.0 = the voice's normal pitch).
  static const double pitch = 1.25;

  /// When the latest word started, and its length, from the voice's
  /// word-by-word progress (if the device reports it).
  DateTime? _wordStart;
  int _wordLetters = 0;
  int _wordSyllables = 1;

  void _heardWord(String word) {
    _wordStart = DateTime.now();
    _wordLetters = word.length;
    _wordSyllables = syllables(word);
  }

  /// How open Boojho's mouth should be right now, 0 (closed) to 1, while he
  /// speaks. If the device reports words, the mouth opens once for each
  /// syllable of the word being spoken and closes between words. If not,
  /// it follows a calm talking rhythm from the clock value [t].
  double mouthOpenness(double t) {
    final start = _wordStart;
    if (start != null) {
      final seconds = DateTime.now().difference(start).inMilliseconds / 1000;
      if (seconds < 1.2) {
        final length = math.max(0.18, _wordLetters * 0.065);
        if (seconds >= length) return 0; // between words
        final wave = math.sin(math.pi * _wordSyllables * seconds / length);
        return 0.25 + 0.75 * wave.abs();
      }
    }
    return talkingRhythm(t);
  }

  /// A natural-looking talking rhythm for a 4-second clock: about four
  /// syllables a second, louder and softer, with short pauses.
  static double talkingRhythm(double t) {
    final s = t * 4; // seconds into the 4-second loop
    final syllable = math.max(0.0, math.sin(s * 2 * math.pi * 4.5));
    final pause = math.sin(s * 2 * math.pi * 0.5) < -0.75 ? 0.0 : 1.0;
    final loud = 0.55 + 0.45 * math.sin(s * 2 * math.pi * 1.25).abs();
    return syllable * pause * loud;
  }

  /// Roughly how many syllables a word has (groups of vowels).
  @visibleForTesting
  static int syllables(String word) {
    final groups = RegExp(r'[aeiouy]+').allMatches(word.toLowerCase()).length;
    return groups < 1 ? 1 : groups;
  }

  /// True when the user has turned Boojho's voice off.
  final ValueNotifier<bool> isMuted = ValueNotifier(false);

  /// The user's setting: does Boojho speak by himself (when a screen
  /// opens, after an answer…)? When false he only speaks when tapped.
  /// Saved on the phone.
  final ValueNotifier<bool> talksByHimself = ValueNotifier(true);

  static const _talksKey = 'boojho_talks_by_himself';

  /// Reads the saved settings (called at start-up by [warmUp]).
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      talksByHimself.value = prefs.getBool(_talksKey) ?? true;
      for (final code in ['en', 'hi']) {
        _chosen[code] = prefs.getString('$_voiceKey$code');
      }
      chosenVoice.value = _chosen[_language];
    } catch (_) {}
  }

  // ---- The voice the user picked ("Boojho's voice" in Profile) ----

  static const _voiceKey = 'boojho_voice_';

  /// The name of the voice the user picked for each language
  /// ('en' / 'hi'); null = pick the best one automatically.
  final Map<String, String?> _chosen = {};

  /// The picked voice's name for the current language (null = automatic).
  final ValueNotifier<String?> chosenVoice = ValueNotifier(null);

  /// Tests set this instead of asking the phone for its voices.
  @visibleForTesting
  static List<Map<String, String>>? testVoices;

  /// The phone's voices for the current language, best first (the same
  /// order [voiceScore] would pick them in). At most 30.
  Future<List<Map<String, String>>> voicesForLanguage() async {
    final all = testVoices ?? await _phoneVoices();
    final usable = [
      for (final v in all)
        if (voiceScore(v, language: _language) > 0) v,
    ];
    usable.sort(
      (a, b) => voiceScore(
        b,
        language: _language,
      ).compareTo(voiceScore(a, language: _language)),
    );
    return usable.take(30).toList();
  }

  Future<List<Map<String, String>>> _phoneVoices() async {
    final tts = await _voice();
    if (tts == null) return [];
    try {
      var voices = await tts.getVoices as List<dynamic>? ?? [];
      // Web browsers load their voice list a moment after the page opens.
      if (voices.isEmpty && kIsWeb) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        voices = await tts.getVoices as List<dynamic>? ?? [];
      }
      return [
        for (final raw in voices)
          Map<String, String>.from(
            (raw as Map).map((k, v) => MapEntry('$k', '$v')),
          ),
      ];
    } catch (error) {
      debugPrint('Could not list the voices: $error');
      return [];
    }
  }

  /// Uses [voice] from now on (null = automatic, the best voice) and saves
  /// the choice for the current language.
  Future<void> chooseVoice(Map<String, String>? voice) async {
    final name = voice?['name'];
    _chosen[_language] = name;
    chosenVoice.value = name;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (name == null) {
        await prefs.remove('$_voiceKey$_language');
      } else {
        await prefs.setString('$_voiceKey$_language', name);
      }
    } catch (_) {}
    final tts = _tts;
    if (tts != null) await _pickClearestVoice(tts);
  }

  /// A friendly name for a voice in the list. iPhone voices have real
  /// names (Rishi, Veena); Android ones are codes ("en-in-x-ene-network"),
  /// so those become "Voice 1", "Voice 2"…
  static String voiceLabel(Map<String, String> voice, int number) {
    final name = voice['name'] ?? '';
    final isCode =
        name.contains('-x-') || !RegExp(r'[a-zA-Z]{3}').hasMatch(name);
    if (isCode || name.length > 28) return tr('Voice {n}', {'n': '$number'});
    return name;
  }

  /// "Indian English · natural, needs internet" and so on.
  static String voiceDetails(Map<String, String> voice) {
    final name = (voice['name'] ?? '').toLowerCase();
    final locale = (voice['locale'] ?? '').toLowerCase().replaceAll('_', '-');
    final accent = switch (locale) {
      'en-in' => tr('Indian English'),
      'en-gb' => tr('British English'),
      'en-us' => tr('American English'),
      'en-au' => tr('Australian English'),
      'hi-in' => tr('Hindi'),
      _ => locale,
    };
    final parts = [accent];
    if (name.contains('network')) {
      parts.add(tr('natural, needs internet'));
    } else if (name.contains('natural') ||
        name.contains('neural') ||
        name.contains('premium') ||
        name.contains('enhanced')) {
      parts.add(tr('natural'));
    }
    final gender = (voice['gender'] ?? '').toLowerCase();
    if (gender == 'male') parts.add(tr('male'));
    if (gender == 'female') parts.add(tr('female'));
    return parts.join(' · ');
  }

  /// Plays a short sample in [voice] (when the user taps it in the list).
  Future<void> preview(Map<String, String> voice) async {
    final tts = await _voice();
    if (tts == null) return;
    await stop();
    await _try(
      'voice',
      () => tts.setVoice({'name': voice['name']!, 'locale': voice['locale']!}),
    );
    final sample = _language == 'hi'
        ? 'नमस्ते! मैं बूझो हूँ। चलो कुछ नया सीखें!'
        : 'Hi! I’m Boojho. Let’s learn something new today!';
    await _speak(sample, keepVoice: true);
  }

  /// Changes and saves [talksByHimself].
  Future<void> setTalksByHimself(bool on) async {
    talksByHimself.value = on;
    if (!on) stop();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_talksKey, on);
    } catch (_) {}
  }

  FlutterTts? _tts;

  /// False right after a [preview] put another voice on for a moment.
  bool _voiceIsSet = true;

  /// 'en' or 'hi': the language Boojho speaks (follows the app's language).
  String _language = 'en';

  /// Switches Boojho to English or Hindi (a Hindi voice from the phone).
  Future<void> useLanguage(String code) async {
    if (code == _language) return;
    _language = code;
    chosenVoice.value = _chosen[code];
    final tts = _tts;
    if (tts == null) return; // set up with this language when first needed
    await stop();
    await _try('language', () => tts.setLanguage(_locale));
    await _pickClearestVoice(tts);
  }

  String get _locale => _language == 'hi' ? 'hi-IN' : 'en-IN';

  /// Goes up by one every time Boojho starts something new or is stopped,
  /// so an older, half-finished speech knows it should stop.
  int _turn = 0;

  /// Gets the voice ready early (called when the app starts, while the
  /// opening animation plays), so Boojho can talk the moment a screen
  /// appears instead of first spending a second or two setting up.
  Future<void> warmUp() async {
    await loadSettings();
    await _voice();
  }

  /// The set-up in progress or done, so it only ever runs once.
  Future<FlutterTts?>? _setup;

  /// Sets up the voice the first time it's needed (or by [warmUp]).
  Future<FlutterTts?> _voice() => _setup ??= _createVoice();

  Future<FlutterTts?> _createVoice() async {
    try {
      final tts = FlutterTts();
      tts.setStartHandler(() => isSpeaking.value = true);
      tts.setCompletionHandler(() => isSpeaking.value = false);
      tts.setCancelHandler(() => isSpeaking.value = false);
      tts.setErrorHandler((_) => isSpeaking.value = false);
      // Many phones and browsers say when each word starts; Boojho's mouth
      // uses this to move with the words (see [mouthOpenness]).
      tts.setProgressHandler((text, start, end, word) => _heardWord(word));

      // Each setting is tried on its own: if one isn't supported on this
      // device, Boojho still talks with the others.
      await _try('language', () => tts.setLanguage(_locale));
      await _pickClearestVoice(tts);
      // A higher, brighter pitch and a normal pace, to sound like a cheerful
      // young boy (closer to the voice sample the user chose).
      // (Phones treat 0.5 as normal speed; web browsers treat 1.0 as normal.)
      await _try('speed', () => tts.setSpeechRate(kIsWeb ? 1.0 : 0.5));
      await _try('pitch', () => tts.setPitch(pitch));
      // Let say() wait for each sentence to finish before the next one.
      await _try('pauses', () => tts.awaitSpeakCompletion(true));
      _tts = tts;
    } catch (error) {
      // No text-to-speech available (for example in tests). Boojho just
      // stays quiet instead of crashing the app.
      debugPrint('Boojho voice not available: $error');
    }
    return _tts;
  }

  Future<void> _try(String what, Future<dynamic> Function() step) async {
    try {
      await step();
    } catch (error) {
      debugPrint('Could not set Boojho\'s $what: $error');
    }
  }

  /// Uses the voice the user picked, if the phone still has it; otherwise
  /// looks at every voice on the device and uses the one with the best
  /// [voiceScore]. If anything goes wrong, the device's default voice is kept.
  Future<void> _pickClearestVoice(FlutterTts tts) async {
    _voiceIsSet = true;
    try {
      var voices = await tts.getVoices as List<dynamic>? ?? [];
      // Web browsers load their voice list a moment after the page opens.
      if (voices.isEmpty && kIsWeb) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        voices = await tts.getVoices as List<dynamic>? ?? [];
      }

      Map<String, String>? best;
      var bestScore = 0;
      final picked = _chosen[_language];
      for (final raw in voices) {
        final voice = Map<String, String>.from(
          (raw as Map).map((k, v) => MapEntry('$k', '$v')),
        );
        if (picked != null && voice['name'] == picked) {
          best = voice;
          break;
        }
        final score = voiceScore(voice, language: _language);
        if (score > bestScore) {
          best = voice;
          bestScore = score;
        }
      }
      if (best != null) {
        await tts.setVoice({'name': best['name']!, 'locale': best['locale']!});
        debugPrint(
          'Boojho is using the voice: ${best['name']} (${best['locale']})',
        );
      }
    } catch (error) {
      debugPrint('Could not choose a voice, using the default: $error');
    }
  }

  /// Gives a voice points for sounding clear. Higher is better;
  /// 0 means "don't use it" (for example, not English).
  @visibleForTesting
  static int voiceScore(Map<String, String> voice, {String language = 'en'}) {
    final name = (voice['name'] ?? '').toLowerCase();
    final locale = (voice['locale'] ?? '').toLowerCase().replaceAll('_', '-');
    final quality = (voice['quality'] ?? '').toLowerCase();
    if (!locale.startsWith(language) || name.isEmpty) return 0;

    var score = 10;
    if (locale == 'hi-in') score += 30;
    // Accent: Indian English first, then British, then American.
    if (locale == 'en-in') score += 30;
    if (locale == 'en-gb') score += 10;
    if (locale == 'en-us') score += 8;
    // Modern, natural-sounding voices (Edge/Windows "Natural", iPhone
    // "Enhanced"/"Premium", Android "high quality", Chrome's Google voices).
    if (name.contains('natural') || name.contains('neural')) score += 40;
    if (quality == 'premium' || name.contains('premium')) score += 35;
    if (quality == 'enhanced' || name.contains('enhanced')) score += 25;
    if (quality == 'very high') score += 20;
    if (quality == 'high') score += 15;
    if (name.contains('google')) score += 25;
    // Android's online Google voices ("…-network") sound the most human.
    if (name.contains('network')) score += 20;
    // Old robotic-sounding voices.
    if (name.contains('espeak') || name.contains('compact')) score -= 40;
    if (quality == 'low' || quality == 'very low') score -= 20;
    // Small preference for a boy's voice, to suit Boojho. (With the higher
    // [pitch] a male voice sounds like a cheerful young boy.)
    final gender = (voice['gender'] ?? '').toLowerCase();
    final soundsMale =
        gender == 'male' ||
        RegExp(r'\bmale\b').hasMatch(name) ||
        ['ravi', 'prabhat', 'rishi', 'madhur', 'hemant'].any(name.contains);
    if (soundsMale) score += 5;
    return score < 1 ? 1 : score;
  }

  /// Changes words that text-to-speech says wrongly into spellings it says
  /// right. "JaKnow" should sound like जा + Know ("Jaa Know").
  @visibleForTesting
  static String forSpeech(String text) {
    final plain = withoutEmojis(text);
    return BoojhoVoice.instance._language == 'hi'
        ? plain.replaceAll(RegExp('jaknow', caseSensitive: false), 'जा नो')
        : _forEnglishSpeech(plain);
  }

  /// Takes out emojis ("Boojh liya! 🎉" → "Boojh liya!"), because the phone
  /// voice reads them out by name ("party popper").
  static String withoutEmojis(String text) => text
      .replaceAll(
        RegExp(
          r'[\p{Extended_Pictographic}\p{Regional_Indicator}\u{FE0F}\u{200D}\u{20E3}\u{1F3FB}-\u{1F3FF}]',
          unicode: true,
        ),
        '',
      )
      .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
      .trim();

  static String _forEnglishSpeech(String text) =>
      text.replaceAll(RegExp('jaknow', caseSensitive: false), 'Jaa Know');

  /// Splits text into sentences: "Hi! How are you?" → ["Hi!", "How are you?"]
  @visibleForTesting
  static List<String> sentences(String text) => text
      .split(RegExp(r'(?<=[.!?।])\s+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  /// Lines recorded once in Boojho's ElevenLabs voice (made with
  /// `tool/make_voice_lines.py`): file name → the EXACT English text the
  /// screen says. The Hindi recording is of that text's Hindi from
  /// `hindiWords`. When a screen says one of these, the sound file plays
  /// instead of text-to-speech. New line: add it here and make its
  /// `assets/voice/en/<name>.mp3` and `assets/voice/hi/<name>.mp3`.
  static const Map<String, String> recordedLines = {
    'intro':
        'Namaste! I’m Boojho, your guide at JaKnow. Every day I’ll '
        'quiz you, share the news and teach you something new.',
    'read_first': 'Read first', // a lesson opens
    'ready_go': 'Ready? Go!', // Speed round starts
    'paheli_time': 'Paheli time! Let’s see if you can guess these.',
    'everyday_pahelis': 'बूझो तो जानें! Here are some everyday pahelis.',
    'full_marks': 'Perfect! Full marks!', // Quiz mix, every answer right
    // SHORT REACTIONS: whole sentences inside longer, changing lines
    // ("Correct! <explanation>"). Only that sentence plays from the
    // recording; the changing rest is read by the phone voice.
    'correct': 'Correct!', // quiz, right answer
    'not_quite': 'Not quite.', // quiz, wrong answer (see recordedHindi)
    'lesson_complete': 'Lesson complete!', // quiz results
    'try_another_set': 'Try another set!',
    'ready_next_lesson': 'Ready for the next lesson?',
    'come_back_tomorrow': 'Come back tomorrow to keep the flame burning.',
    'perfect_score': 'Perfect score!',
    'well_done': 'Well done!',
    'good_effort': 'Good effort!',
    'every_mistake': 'Every mistake is a lesson.',
    'new_best': 'That’s a new best!', // game results
    'again_states': 'Play again for new states!', // Map game
    'again_mix': 'Play again for a new mix!', // Quiz mix
    'again_beat_best': 'Try again to beat your best!', // Speed round
    'again_puzzles': 'Play again for new puzzles!', // Who am I?
    'start_streak': 'Let’s start your streak today!', // Home greeting
    'lesson_done': 'Lesson done!', // a lesson's quiz is finished
    // Paheli answers. "Boojh liya!" is Hindi, so its English file is the
    // same Hindi recording (it sounded right only in the Hindi voice).
    'boojh_liya': 'Boojh liya!',
    'almost': 'Almost!',
  };

  /// The Hindi of recorded lines that are only PART of a translated phrase,
  /// so `hindiWords` has no entry of their own.
  static const Map<String, String> recordedHindi = {
    'not_quite': 'थोड़ा चूक गए।', // from "Not quite. The answer is {answer}."
    'boojh_liya': 'बूझ लिया!', // from "Boojh liya! 🎉 It’s {answer}."
    'almost': 'लगभग!', // from "Almost! The answer is {answer}."
  };

  /// The sound file for [text] in [language] ('en' / 'hi'), or null if
  /// that line wasn't recorded.
  @visibleForTesting
  static String? recordingFor(String text, String language) {
    for (final line in recordedLines.entries) {
      final spoken = language == 'hi'
          ? recordedHindi[line.key] ?? hindiWords[line.value]
          : line.value;
      if (spoken != null && text.trim() == spoken) {
        return 'assets/voice/$language/${line.key}.mp3';
      }
    }
    return null;
  }

  /// Plays recorded lines (made the first time one is needed).
  AudioPlayer? _player;

  /// Plays the sound file [asset]. Returns false if it couldn't be played,
  /// so Boojho can say the line with text-to-speech instead.
  Future<bool> _playRecording(String asset, int myTurn) async {
    try {
      final player = _player ??= AudioPlayer();
      await player.setAsset(asset);
      if (myTurn != _turn || isMuted.value) return true;
      _wordStart = null; // no word timings: the mouth uses talkingRhythm
      isSpeaking.value = true;
      // Finishes when the line ends or is stopped (never waits over 30 s).
      await player.play().timeout(const Duration(seconds: 30));
      return true;
    } catch (error) {
      debugPrint('Boojho could not play $asset: $error');
      return false;
    } finally {
      if (myTurn == _turn) isSpeaking.value = false;
    }
  }

  /// Boojho reads [text] out loud BY HIMSELF (a screen opened, an answer
  /// was picked…), unless the voice is muted or the user turned
  /// [talksByHimself] off. Anything he was already saying is stopped first.
  Future<void> say(String text) async {
    if (isMuted.value || !talksByHimself.value) return;
    await _speak(text);
  }

  /// Boojho reads [text] because the user ASKED (tapped 🔊 or his face):
  /// always speaks, and turns the mute off.
  Future<void> sayNow(String text) async {
    if (isMuted.value) isMuted.value = false;
    await _speak(text);
  }

  /// To sound more natural he says one sentence at a time, with a short
  /// pause in between, the way people talk.
  Future<void> _speak(String text, {bool keepVoice = false}) async {
    final tts = await _voice();
    if (tts == null) return;
    // After a preview, go back to the chosen voice.
    if (!keepVoice && !_voiceIsSet) await _pickClearestVoice(tts);
    _voiceIsSet = !keepVoice;
    final myTurn = ++_turn;
    try {
      if (isSpeaking.value) {
        await _player?.stop();
        await tts.stop();
        // Web browsers need a moment to finish stopping; if we speak too
        // soon, the new sentence is silently ignored.
        if (kIsWeb) {
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
      }
      final recording = keepVoice ? null : recordingFor(text, _language);
      if (recording != null && await _playRecording(recording, myTurn)) {
        return;
      }
      for (final sentence in sentences(text)) {
        // Stop if something newer started, or the voice was muted.
        if (myTurn != _turn || isMuted.value) return;
        // A recorded sentence ("Correct!") plays in Boojho's own voice.
        final clip = keepVoice ? null : recordingFor(sentence, _language);
        if (clip != null && await _playRecording(clip, myTurn)) {
          if (myTurn != _turn) return;
          await Future<void>.delayed(const Duration(milliseconds: 150));
          continue;
        }
        if (withoutEmojis(sentence).isEmpty) continue; // only emojis
        // Waits until the sentence is finished (never longer than 20 s,
        // in case the device forgets to tell us it's done).
        await tts
            .speak(forSpeech(sentence))
            .timeout(const Duration(seconds: 20), onTimeout: () => null);
        if (myTurn != _turn) return;
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    } catch (error) {
      isSpeaking.value = false;
      debugPrint('Boojho could not speak: $error');
    }
  }

  /// Stops talking right away.
  Future<void> stop() async {
    _turn++; // tells any speech in progress to stop
    isSpeaking.value = false;
    try {
      await _player?.stop();
      await _tts?.stop();
    } catch (_) {
      // Nothing to stop.
    }
  }

  /// Turns the voice off (and stops talking) or back on.
  void setMuted(bool muted) {
    isMuted.value = muted;
    if (muted) stop();
  }
}
