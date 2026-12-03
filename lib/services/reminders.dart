import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../l10n/language.dart';
import '../theme/app_colors.dart';

/// Phone notifications (reminders) from JaKnow.
///
/// COME-BACK REMINDER: every time the app is opened, the old reminder is
/// cancelled and a new one is set for 6:30 pm two days later. So it only
/// appears if the user has not opened the app for 2 days in a row
/// (opened Monday → Wednesday evening; opened again Tuesday → moved to
/// Thursday). Everything happens on the phone: no server needed.
///
/// Tests never call [setUp], so all of this does nothing in tests.
class Reminders {
  Reminders._();

  static final Reminders instance = Reminders._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// true once [setUp] has worked (only on a real phone).
  bool _ready = false;

  /// Each kind of reminder has its own number, so it can be replaced.
  static const int comeBackId = 1;

  /// Saved on the phone: have we already asked to allow notifications?
  static const String _askedKey = 'reminders_asked';

  /// When the come-back reminder appears, after the app was last opened
  /// at [lastOpened]: 6:30 pm, two days later (phone's own time).
  static DateTime comeBackTime(DateTime lastOpened) =>
      DateTime(lastOpened.year, lastOpened.month, lastOpened.day + 2, 18, 30);

  /// Gets notifications ready (call once when the app starts).
  Future<void> setUp() async {
    if (kIsWeb) return;
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          // The small star icon in the phone's top bar.
          android: AndroidInitializationSettings('ic_notification'),
          // Don't ask on iPhone yet: [askPermissionOnce] asks on Home.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    } catch (_) {
      // Notifications not available on this device: the app works without.
    }
  }

  /// Asks the user to allow notifications, only the first time Home opens.
  Future<void> askPermissionOnce() async {
    if (!_ready) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_askedKey) ?? false) return;
      await prefs.setBool(_askedKey, true);
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {
      // Couldn't ask: no reminders, the app works without.
    }
  }

  /// Call whenever the app is opened or comes back to the front:
  /// moves the come-back reminder to 2 days from today.
  Future<void> appOpened() async {
    if (!_ready) return;
    try {
      await _plugin.cancel(id: comeBackId);
      final when = comeBackTime(DateTime.now());
      await _plugin.zonedSchedule(
        id: comeBackId,
        // The phone's local 6:30 pm, given to the plugin as UTC time.
        scheduledDate: tz.TZDateTime.from(when.toUtc(), tz.UTC),
        // "Inexact" = may come a few minutes late, but needs no special
        // permission and saves battery.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: tr('Boojho misses you! 👋'),
        body: tr(
          'You haven’t opened JaKnow for 2 days. Today’s quiz and 5 fresh '
          'current affairs are waiting for you.',
        ),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'come_back',
            tr('Reminders'),
            channelDescription: tr(
              'A reminder from Boojho when you miss 2 days',
            ),
            color: AppColors.indigo,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (_) {
      // Couldn't set the reminder: try again next time the app opens.
    }
  }
}
