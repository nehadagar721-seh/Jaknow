import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/data/mistakes.dart';
import 'package:jaknow/data/quiz_questions.dart';
import 'package:jaknow/screens/quiz_screen.dart';
import 'package:jaknow/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

QuizQuestion q(int n, {List<String>? options, int correct = 0}) => QuizQuestion(
  topic: 'History',
  question: 'Question $n?',
  options: options ?? ['Right $n', 'B', 'C', 'D'],
  correctIndex: correct,
  explanation: 'Because $n.',
);

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    MistakeBook.reset();
  });

  test('a wrong answer is kept; a right one later fixes it', () async {
    await MistakeBook.answered(q(1), right: false);
    await MistakeBook.answered(q(2), right: false);
    await MistakeBook.answered(q(1), right: false); // no double
    expect(MistakeBook.count.value, 2);

    // Same question with the answers in another order still counts.
    await MistakeBook.answered(
      q(1, options: ['B', 'Right 1', 'C', 'D'], correct: 1),
      right: true,
    );
    expect(MistakeBook.count.value, 1);
    // A right answer to a question that was never wrong changes nothing.
    await MistakeBook.answered(q(3), right: true);
    expect(MistakeBook.count.value, 1);

    // Saved on the phone: still there after the app restarts.
    MistakeBook.reset();
    expect(await MistakeBook.load(), 1);
    final round = await MistakeBook.round();
    expect(round.single.question, 'Question 2?');
    expect(round.single.correctAnswer, 'Right 2');
  });

  test('keeps at most 100, and a round has at most 10', () async {
    for (var i = 0; i < 120; i++) {
      await MistakeBook.answered(q(i), right: false);
    }
    expect(MistakeBook.count.value, MistakeBook.maxKept);
    final round = await MistakeBook.round();
    expect(round, hasLength(MistakeBook.roundSize));
    // The oldest still kept (20…29) come first.
    expect(round.map((r) => r.question).toSet(), {
      for (var i = 20; i < 30; i++) 'Question $i?',
    });
  });

  testWidgets('the quiz saves a wrong answer', (tester) async {
    tester.view.physicalSize = const Size(390, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const QuizScreen()),
    );
    await tester.pump();
    final first = todaysQuiz[0];
    await tester.tap(
      find.text(first.options.firstWhere((o) => o != first.correctAnswer)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(MistakeBook.count.value, 1);
    expect((await MistakeBook.round()).single.question, first.question);
  });
}
