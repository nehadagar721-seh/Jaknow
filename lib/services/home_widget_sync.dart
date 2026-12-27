import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../data/daily_quiz.dart';
import '../l10n/language.dart';

/// The JaKnow HOME SCREEN WIDGET (Android): Boojho's face, the streak,
/// whether today's quiz is done, and today's "Did you know?" fact.
///
/// The app saves the words here; the widget itself
/// (android/.../JaKnowWidgetProvider.java) only shows them. It checks the
/// India date itself, so after midnight it says the quiz is waiting even
/// if the app hasn't been opened yet.
class JaKnowWidget {
  JaKnowWidget._();

  static const androidName = 'JaKnowWidgetProvider';
  static const qualifiedName = 'com.example.jaknow.JaKnowWidgetProvider';

  /// Tests (and web/iPhone) skip it.
  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @visibleForTesting
  static Map<String, String>? lastSaved;

  /// "2026-12-27": the India date the widget compares with.
  static String dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  /// The words the widget shows, in the app's language.
  static Map<String, String> words({
    required int streak,
    required bool doneToday,
    String? fact,
    DateTime? today,
  }) {
    final day = today ?? indiaToday();
    final lastDone = doneToday
        ? day
        : streak > 0
        ? day.subtract(const Duration(days: 1)) // streak still alive
        : null;
    return {
      'last_done_day': lastDone == null ? '' : dayKey(lastDone),
      'streak_text': streak == 1
          ? tr('🔥 1 day streak')
          : tr('🔥 {n} day streak', {'n': '$streak'}),
      'no_streak_text': tr('🔥 Start your streak today!'),
      'done_text': tr('✅ Today’s quiz done'),
      'todo_text': tr('Today’s quiz is waiting!'),
      'fact_title': tr('💡 DID YOU KNOW?'),
      'fact': fact ?? '',
    };
  }

  /// Saves the words and redraws the widget (does nothing if there is no
  /// widget or this isn't an Android phone).
  static Future<void> update({
    required int streak,
    required bool doneToday,
    String? fact,
  }) async {
    final data = words(streak: streak, doneToday: doneToday, fact: fact);
    lastSaved = data;
    if (!_supported) return;
    try {
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData<String>(e.key, e.value);
      }
      await HomeWidget.updateWidget(
        androidName: androidName,
        qualifiedAndroidName: qualifiedName,
      );
    } catch (error) {
      debugPrint('JaKnow widget not updated: $error');
    }
  }
}
