import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/main.dart';
import 'package:jaknow/services/backend.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    Backend.instance = MemoryBackend();
  });

  test('spots a failed login in the address Supabase sends back to', () {
    expect(
      Backend.urlHasSignInError(
        Uri.parse(
          'http://localhost:3000/?error=server_error&error_code=unexpected_failure'
          '&error_description=Unable+to+exchange+external+code',
        ),
      ),
      isTrue,
    );
    expect(
      Backend.urlHasSignInError(
        Uri.parse(
          'http://localhost:3000/#error=server_error&error_description=x',
        ),
      ),
      isTrue,
    );
    expect(
      Backend.urlHasSignInError(Uri.parse('http://localhost:3000/?code=abc')),
      isFalse,
    );
    expect(
      Backend.urlHasSignInError(Uri.parse('http://localhost:3000/')),
      isFalse,
    );
  });

  testWidgets('a failed Google login shows a message', (tester) async {
    Backend.googleSignInFailed.value = true;
    await tester.pumpWidget(const JaKnowApp(showSplash: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Google sign-in didn’t work'), findsOneWidget);
    expect(Backend.googleSignInFailed.value, isFalse);
  });
}
