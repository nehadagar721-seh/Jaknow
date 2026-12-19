import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Boojho's ears: the 🎤 in his chat. Uses the phone's own speech
/// recognition (free, no server), through the `speech_to_text` package.
///
/// Tests replace [instance] with a fake that "hears" fixed words.
class BoojhoEars {
  BoojhoEars();

  static BoojhoEars instance = BoojhoEars();

  /// True while the microphone is on.
  final ValueNotifier<bool> isListening = ValueNotifier(false);

  SpeechToText? _speech;

  /// Gets speech recognition ready. The first time, the phone asks the
  /// user to allow the microphone. False = not allowed, or this phone has
  /// no speech recognition.
  Future<bool> _ready() async {
    try {
      final speech = _speech ??= SpeechToText();
      return await speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            isListening.value = false;
          }
        },
        onError: (error) {
          debugPrint('Boojho could not hear: ${error.errorMsg}');
          isListening.value = false;
          _onEnd?.call();
        },
      );
    } catch (error) {
      debugPrint('Speech recognition not available: $error');
      return false;
    }
  }

  /// Called once when listening ends without words (an error, silence).
  VoidCallback? _onEnd;

  /// Listens to the user. [onWords] gets the words heard so far, again and
  /// again while they speak, and `done: true` once they stop. [onEnd] is
  /// called if it stops with an error. Returns false when the phone can't
  /// listen (the microphone isn't allowed, or no speech recognition).
  Future<bool> listen({
    required String language,
    required void Function(String words, bool done) onWords,
    VoidCallback? onEnd,
  }) async {
    if (!await _ready()) return false;
    _onEnd = onEnd;
    try {
      isListening.value = true;
      await _speech!.listen(
        onResult: (result) {
          if (result.finalResult) isListening.value = false;
          onWords(result.recognizedWords, result.finalResult);
        },
        listenOptions: SpeechListenOptions(
          // Indian English or Hindi, to match the app.
          localeId: language == 'hi' ? 'hi_IN' : 'en_IN',
          listenFor: const Duration(seconds: 20),
          // Stop after 3 quiet seconds: the question is finished.
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.search,
        ),
      );
      return true;
    } catch (error) {
      debugPrint('Boojho could not start listening: $error');
      isListening.value = false;
      return false;
    }
  }

  /// Stops listening; the words heard so far still arrive as the final
  /// result.
  Future<void> stop() async {
    try {
      await _speech?.stop();
    } catch (_) {}
    isListening.value = false;
  }

  /// Stops listening and throws the words away (leaving the screen).
  Future<void> cancel() async {
    _onEnd = null;
    try {
      await _speech?.cancel();
    } catch (_) {}
    isListening.value = false;
  }
}
