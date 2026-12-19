import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/screens/boojho_chat_screen.dart';
import 'package:jaknow/services/boojho_ears.dart';
import 'package:jaknow/theme/app_theme.dart';

/// A pretend microphone: "hears" [words] (or says no, like a phone where
/// the microphone isn't allowed).
class FakeEars extends BoojhoEars {
  FakeEars(this.words, {this.allowed = true});

  final String words;
  final bool allowed;
  void Function(String, bool)? _onWords;

  @override
  Future<bool> listen({
    required String language,
    required void Function(String words, bool done) onWords,
    VoidCallback? onEnd,
  }) async {
    if (!allowed) return false;
    isListening.value = true;
    _onWords = onWords;
    onWords(words.split(' ').first, false); // words so far…
    return true;
  }

  /// The user stops talking: the whole question arrives.
  void finish() {
    isListening.value = false;
    _onWords?.call(words, true);
  }
}

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);
  tearDown(() => BoojhoEars.instance = BoojhoEars());

  Future<void> openChat(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const BoojhoChatScreen()),
    );
    await tester.pump();
  }

  testWidgets('🎤 listens, shows the words, then asks Boojho', (tester) async {
    final ears = FakeEars('Who wrote the national anthem?');
    BoojhoEars.instance = ears;
    await openChat(tester);

    await tester.tap(find.byKey(const Key('chat-mic')));
    await tester.pump();
    await tester.pump();
    expect(ears.isListening.value, isTrue);
    expect(find.text('Who'), findsOneWidget); // heard so far, in the box

    ears.finish();
    await tester.pump();
    // The spoken question is sent like a typed one…
    expect(find.text('Who wrote the national anthem?'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    // …and Boojho answers.
    expect(find.textContaining('Tagore'), findsWidgets);
  });

  testWidgets('says so when the microphone is not allowed', (tester) async {
    BoojhoEars.instance = FakeEars('hello', allowed: false);
    await openChat(tester);
    await tester.tap(find.byKey(const Key('chat-mic')));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('allow the microphone'), findsOneWidget);
  });

  testWidgets('hearing nothing asks to try again', (tester) async {
    final ears = FakeEars('');
    BoojhoEars.instance = ears;
    await openChat(tester);
    await tester.tap(find.byKey(const Key('chat-mic')));
    await tester.pump();
    await tester.pump();
    ears.finish();
    await tester.pump();
    expect(find.textContaining('didn’t hear anything'), findsOneWidget);
  });
}
