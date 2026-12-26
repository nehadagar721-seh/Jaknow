import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

/// DARK MODE setting: 'system' (follow the phone, the default), 'light' or
/// 'dark'. Saved on the phone. When the look changes, [changes] goes up
/// and main.dart redraws every screen in place (you stay where you are).
class Appearance {
  Appearance._();

  static const choices = ['system', 'light', 'dark'];
  static const _key = 'appearance';

  /// What the user picked.
  static String choice = 'system';

  /// Goes up by one each time the app switches between day and night.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  static Brightness _phone = Brightness.light;

  /// Reads the saved choice (main.dart, before the app starts).
  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      if (choices.contains(saved)) choice = saved!;
    } catch (_) {}
    _phone = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    _apply();
  }

  /// The user picked [value] in Profile → Study settings.
  static Future<void> choose(String value) async {
    if (!choices.contains(value)) return;
    choice = value;
    _apply();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, value);
    } catch (_) {}
  }

  /// The phone switched between its light and dark look.
  static void phoneChanged(Brightness brightness) {
    _phone = brightness;
    _apply();
  }

  static void _apply() {
    final dark =
        choice == 'dark' || (choice == 'system' && _phone == Brightness.dark);
    if (dark == AppColors.isDark) return;
    AppColors.isDark = dark;
    changes.value++;
  }

  /// Back to the day look (tests).
  @visibleForTesting
  static void reset() {
    choice = 'system';
    _phone = Brightness.light;
    AppColors.isDark = false;
  }
}
