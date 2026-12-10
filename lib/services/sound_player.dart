import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Plays the short sound of an audio question ("Which instrument is
/// this?"). One clip at a time; `isPlaying` lets the play button switch
/// between ▶ and ⏸.
class SoundPlayer {
  SoundPlayer._();
  static final SoundPlayer instance = SoundPlayer._();

  /// Tests have no real speaker: they set this to false.
  static bool enabled = true;

  AudioPlayer? _player;

  /// True while a clip is playing.
  final ValueNotifier<bool> isPlaying = ValueNotifier(false);

  /// The clip now playing (an asset path like 'assets/sounds/sitar.mp3').
  String? playing;

  Future<void> play(String asset) async {
    playing = asset;
    isPlaying.value = true;
    if (!enabled) return;
    try {
      final player = _player ??= AudioPlayer()
        ..onPlayerComplete.listen((_) => isPlaying.value = false);
      await player.stop();
      // AssetSource wants the path without the leading "assets/".
      await player.play(AssetSource(asset.replaceFirst('assets/', '')));
    } catch (_) {
      // No sound (e.g. no speaker plug-in): never crash the quiz.
      isPlaying.value = false;
    }
  }

  Future<void> stop() async {
    isPlaying.value = false;
    playing = null;
    if (!enabled) return;
    try {
      await _player?.stop();
    } catch (_) {}
  }
}
