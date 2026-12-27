import 'package:flutter_test/flutter_test.dart';
import 'package:jaknow/services/home_widget_sync.dart';

void main() {
  final today = DateTime(2026, 12, 27);

  test('quiz done today: the widget knows today is done', () {
    final w = JaKnowWidget.words(
      streak: 7,
      doneToday: true,
      fact: 'The Bhimbetka rock shelters are a UNESCO site.',
      today: today,
    );
    expect(w['last_done_day'], '2026-12-27');
    expect(w['streak_text'], '🔥 7 day streak');
    expect(w['fact'], contains('Bhimbetka'));
  });

  test('not done yet but the streak is alive: done yesterday', () {
    final w = JaKnowWidget.words(streak: 3, doneToday: false, today: today);
    expect(w['last_done_day'], '2026-12-26');
    expect(w['todo_text'], 'Today’s quiz is waiting!');
  });

  test('no streak: nothing done', () {
    final w = JaKnowWidget.words(streak: 0, doneToday: false, today: today);
    expect(w['last_done_day'], '');
    expect(w['fact'], '');
    expect(JaKnowWidget.dayKey(DateTime(2027, 1, 5)), '2027-01-05');
  });
}
