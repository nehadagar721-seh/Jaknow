import 'package:flutter/material.dart';

import 'l10n/language.dart';
import 'screens/class_screen.dart';
import 'screens/home_screen.dart';
import 'screens/language_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'services/backend.dart';
import 'services/boojho_voice.dart';
import 'services/reminders.dart';
import 'theme/app_theme.dart';
import 'theme/appearance.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Connect to Supabase (or test mode) and log back in if possible.
  await Backend.setUp();
  // English or Hindi, as chosen before (English until the user picks).
  await Language.load();
  // Light or dark look, as chosen before (follows the phone until then).
  await Appearance.load();
  BoojhoVoice.instance.useLanguage(Language.current.value);
  Language.current.addListener(
    () => BoojhoVoice.instance.useLanguage(Language.current.value),
  );
  // Get Boojho's voice ready now (not awaited: it finishes while the
  // opening plays), so he starts talking as soon as the first screen shows.
  BoojhoVoice.instance.warmUp();
  // Reminders: get notifications ready and move the "come back" reminder
  // to 2 days from today (it only shows if the app isn't opened by then).
  await Reminders.instance.setUp();
  Reminders.instance.appOpened();
  runApp(const JaKnowApp());
}

/// The root of the app: sets the theme and the first screen.
class JaKnowApp extends StatefulWidget {
  const JaKnowApp({super.key, this.showSplash = true});

  /// false = skip the animated opening and the language question (tests).
  final bool showSplash;

  @override
  State<JaKnowApp> createState() => _JaKnowAppState();
}

/// Shows short messages at the bottom of whichever screen is open.
final GlobalKey<ScaffoldMessengerState> appMessenger =
    GlobalKey<ScaffoldMessengerState>();

class _JaKnowAppState extends State<JaKnowApp> {
  // The opening plays once per app start, not again after a language switch.
  bool _openingPlayed = false;

  // Coming back to the app (from another app or the phone's home screen)
  // also counts as opening it: move the come-back reminder again.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: Reminders.instance.appOpened,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle; // starts listening
    // Dark mode: redraw every screen in place when the look changes.
    Appearance.changes.addListener(_redrawEverything);
    WidgetsBinding.instance.platformDispatcher.onPlatformBrightnessChanged =
        () => Appearance.phoneChanged(
          WidgetsBinding.instance.platformDispatcher.platformBrightness,
        );
    // A Google login that came back with an error: say so (on whichever
    // screen is open) instead of silently showing the start again.
    Backend.googleSignInFailed.addListener(_googleFailed);
    WidgetsBinding.instance.addPostFrameCallback((_) => _googleFailed());
  }

  void _googleFailed() {
    if (!Backend.googleSignInFailed.value) return;
    Backend.googleSignInFailed.value = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      appMessenger.currentState?.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(
            tr(
              'Google sign-in didn’t work. Please try again, or use your '
              'mobile number.',
            ),
          ),
        ),
      );
    });
  }

  /// Colours are read when a screen is drawn, so after a switch to (or
  /// from) dark mode every screen is drawn again; open screens stay open.
  void _redrawEverything() {
    if (!mounted) return;
    setState(() {}); // new theme for MaterialApp
    void redraw(Element element) {
      element.markNeedsBuild();
      element.visitChildren(redraw);
    }

    (context as Element).visitChildren(redraw);
  }

  @override
  void dispose() {
    Appearance.changes.removeListener(_redrawEverything);
    Backend.googleSignInFailed.removeListener(_googleFailed);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app whenever a language is chosen, so every
    // screen shows the new language straight away.
    return ValueListenableBuilder<int>(
      valueListenable: Language.changes,
      builder: (context, version, _) {
        final profile = Backend.instance.currentProfile;
        // Already logged in? Home. Otherwise Welcome. Logged in but never
        // picked a class (e.g. a new Google account)? The class step first.
        Widget start = profile == null
            ? const WelcomeScreen()
            : profile.studentClass.isEmpty
            ? ClassScreen(name: profile.firstName)
            : HomeScreen(name: profile.firstName, dailyGoal: profile.dailyGoal);
        // The very first time: ask for the language first.
        if (widget.showSplash && !Language.chosen) {
          start = const LanguageScreen();
        }
        final playOpening = widget.showSplash && !_openingPlayed;
        _openingPlayed = true;
        return MaterialApp(
          key: ValueKey(version),
          scaffoldMessengerKey: appMessenger,
          title: 'JaKnow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light, // follows dark mode (AppColors.isDark)
          themeAnimationDuration: Duration.zero,
          // The animated opening (logo, then Boojho) comes first.
          home: playOpening ? SplashScreen(next: start) : start,
        );
      },
    );
  }
}
