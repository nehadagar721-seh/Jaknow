import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/screens/profile_screen.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    Backend.instance = MemoryBackend();
  });

  test('deleting the account removes it and its groups', () async {
    final backend = Backend.instance;
    await backend.signUp(
      name: 'Neha',
      mobile: '9876543210',
      password: '123456',
    );
    await backend.createGroup('My family');
    await backend.deleteAccount();
    expect(backend.currentProfile, isNull);
    // The login is gone: the same number can't log in any more…
    expect(
      () => backend.logIn(mobile: '9876543210', password: '123456'),
      throwsA(isA<BackendException>()),
    );
    // …but can sign up again as a new account, with no old groups.
    await backend.signUp(
      name: 'Neha',
      mobile: '9876543210',
      password: '123456',
    );
    expect(await backend.myGroups(), isEmpty);
  });

  testWidgets('Profile asks first, then deletes and goes to Welcome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await Backend.instance.signUp(
      name: 'Neha Dagar',
      mobile: '9876543210',
      password: '123456',
    );
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const ProfileScreen()),
    );
    await tester.pump(const Duration(seconds: 1));
    final button = find.byKey(const ValueKey('delete-account'));
    await tester.scrollUntilVisible(button, 300);
    await tester.pump();

    // Cancel keeps the account.
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('delete-account-cancel')));
    await tester.pumpAndSettle();
    expect(Backend.instance.currentProfile, isNotNull);

    // Delete forever removes it and opens Welcome.
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('delete-account-confirm')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(Backend.instance.currentProfile, isNull);
    expect(find.text('Let’s begin'), findsOneWidget);
    expect(find.text('Your account has been deleted.'), findsOneWidget);
  });
}
