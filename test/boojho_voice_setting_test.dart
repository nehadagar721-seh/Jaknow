import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/services/boojho_voice.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('"Boojho talks by himself" is on at first, and is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final voice = BoojhoVoice.instance;
    await voice.loadSettings();
    expect(voice.talksByHimself.value, isTrue);

    await voice.setTalksByHimself(false);
    expect(voice.talksByHimself.value, isFalse);
    voice.talksByHimself.value = true; // as if the app restarted…
    await voice.loadSettings(); // …and read the saved choice
    expect(voice.talksByHimself.value, isFalse);

    // Tapping 🔊 (sayNow) also turns a muted voice back on.
    voice.setMuted(true);
    await voice.sayNow('Hello');
    expect(voice.isMuted.value, isFalse);
    await voice.setTalksByHimself(true);
  });
}
