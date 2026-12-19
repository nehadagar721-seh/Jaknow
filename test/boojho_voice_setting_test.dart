import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/screens/profile_screen.dart';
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

  const voices = [
    {'name': 'en-us-x-sfg-local', 'locale': 'en-US'},
    {'name': 'en-in-x-ene-network', 'locale': 'en-IN'},
    {'name': 'en-in-x-end-local', 'locale': 'en-IN'},
    {'name': 'Rishi', 'locale': 'en-IN', 'gender': 'male'},
    {'name': 'hi-in-x-hia-local', 'locale': 'hi-IN'},
  ];

  test(
    'the voice list is best first, English only, network voices on top',
    () async {
      BoojhoVoice.testVoices = voices;
      final list = await BoojhoVoice.instance.voicesForLanguage();
      expect(list.map((v) => v['name']), [
        'en-in-x-ene-network',
        'Rishi',
        'en-in-x-end-local',
        'en-us-x-sfg-local',
      ]);
      expect(BoojhoVoice.voiceLabel(list[0], 1), 'Voice 1');
      expect(BoojhoVoice.voiceLabel(list[1], 2), 'Rishi');
      expect(
        BoojhoVoice.voiceDetails(list[0]),
        'Indian English · natural, needs internet',
      );
      expect(BoojhoVoice.voiceDetails(list[1]), 'Indian English · male');
      BoojhoVoice.testVoices = null;
    },
  );

  test('a picked voice is saved; Automatic forgets it', () async {
    SharedPreferences.setMockInitialValues({});
    final voice = BoojhoVoice.instance;
    await voice.loadSettings();
    expect(voice.chosenVoice.value, isNull);
    await voice.chooseVoice(voices[3]);
    expect(voice.chosenVoice.value, 'Rishi');
    voice.chosenVoice.value = null; // as if the app restarted…
    await voice.loadSettings();
    expect(voice.chosenVoice.value, 'Rishi');
    await voice.chooseVoice(null);
    await voice.loadSettings();
    expect(voice.chosenVoice.value, isNull);
  });

  testWidgets('the voice picker lists voices; tapping one picks it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    BoojhoVoice.testVoices = voices;
    await BoojhoVoice.instance.loadSettings();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BoojhoVoicePicker())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Automatic'), findsOneWidget);
    expect(find.text('Rishi'), findsOneWidget);
    expect(find.text('Voice 1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('voice-Rishi')));
    await tester.pumpAndSettle();
    expect(BoojhoVoice.instance.chosenVoice.value, 'Rishi');

    await tester.tap(find.byKey(const Key('voice-automatic')));
    await tester.pumpAndSettle();
    expect(BoojhoVoice.instance.chosenVoice.value, isNull);
    BoojhoVoice.testVoices = null;
  });
}
