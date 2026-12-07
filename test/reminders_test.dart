import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/services/reminders.dart';

void main() {
  test('the come-back reminder is 6:30 pm, two days after opening', () {
    // Opened on Monday 1 Dec morning → Wednesday 3 Dec evening.
    expect(
      Reminders.comeBackTime(DateTime(2026, 12, 1, 9, 15)),
      DateTime(2026, 12, 3, 18, 30),
    );
    // Opened late at night: still two days later, same evening time.
    expect(
      Reminders.comeBackTime(DateTime(2026, 12, 1, 23, 50)),
      DateTime(2026, 12, 3, 18, 30),
    );
    // Across the end of a month and a year.
    expect(
      Reminders.comeBackTime(DateTime(2026, 12, 30, 12)),
      DateTime(2027, 1, 1, 18, 30),
    );
  });

  test('without set-up (tests, web) reminders quietly do nothing', () async {
    await Reminders.instance.appOpened();
    await Reminders.instance.askPermissionOnce();
  });
}
