import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/services/boojho_voice.dart';

void main() {
  test('Boojho does not read emojis out loud', () {
    expect(
      BoojhoVoice.withoutEmojis('Boojh liya! 🎉 It’s the Taj Mahal.'),
      'Boojh liya! It’s the Taj Mahal.',
    );
    expect(
      BoojhoVoice.withoutEmojis('🔥 3 in a row! 👍🏽 🇮🇳'),
      '3 in a row!',
    );
    expect(BoojhoVoice.withoutEmojis('🧩'), '');
    // Hindi letters, numbers and ₹ stay.
    expect(
      BoojhoVoice.withoutEmojis('बूझ लिया! 🎉 ₹100, 1947'),
      'बूझ लिया! ₹100, 1947',
    );
    expect(
      BoojhoVoice.forSpeech('Welcome to JaKnow! 🎉'),
      'Welcome to Jaa Know!',
    );
  });
}
