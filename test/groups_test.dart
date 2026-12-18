import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jaknow/screens/challenge_screen.dart';
import 'package:jaknow/screens/leaderboard_screen.dart';
import 'package:jaknow/services/backend.dart';
import 'package:jaknow/theme/app_theme.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    Backend.instance = MemoryBackend();
  });

  Future<void> signUp(String name, String mobile, String studentClass) async {
    final p = await Backend.instance.signUp(
      name: name,
      mobile: mobile,
      password: '123456',
    );
    await Backend.instance.saveChoices(p.copyWith(studentClass: studentClass));
  }

  test('codes are cleaned: case, spaces and dashes don\'t matter', () {
    expect(StudyGroup.cleanCode(' k7q-m2x '), 'K7QM2X');
  });

  test('make a group, a friend joins with the code, one board', () async {
    final b = Backend.instance;
    await signUp('Neha Dagar', '9876543210', 'Not a student');
    final family = await b.createGroup('  Sharma   family ');
    expect(family.name, 'Sharma family');
    expect(family.code.length, 6);
    expect(family.isOwner, isTrue);
    await b.recordQuiz(correct: 3, total: 5);
    await b.logOut();

    await signUp('Ravi Kumar', '9123456780', 'Class 8');
    await b.recordQuiz(correct: 5, total: 5);
    expect(() => b.joinGroup('ZZZZZZ'), throwsA(isA<BackendException>()));
    final joined = await b.joinGroup(family.code.toLowerCase());
    expect(joined.members, 2);
    expect(joined.isOwner, isFalse);

    final board = await b.groupLeaderboard(family.id);
    expect(board.map((e) => e.name), ['Ravi K.', 'Neha D.']);
    expect(board.first.isMe, isTrue);

    await b.leaveGroup(family.id);
    expect(await b.myGroups(), isEmpty);
    expect(await b.groupLeaderboard(family.id), isEmpty); // not a member
  });

  test('a name must be 2 to 40 letters', () async {
    await signUp('Neha Dagar', '9876543210', 'Class 8');
    expect(
      () => Backend.instance.createGroup('A'),
      throwsA(isA<BackendException>()),
    );
  });

  testWidgets('the Groups tab: make a group, invite, see the board', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <Uri>[];
    final before = ChallengeScreen.openLink;
    ChallengeScreen.openLink = (uri) async {
      opened.add(uri);
      return true;
    };
    addTearDown(() => ChallengeScreen.openLink = before);
    await signUp('Neha Dagar', '9876543210', 'Not a student');

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const LeaderboardScreen(board: Board.groups),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Play with your own people'), findsOneWidget);

    await tester.tap(find.byKey(const Key('group-create')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(
      find.byKey(const Key('group-name-field')),
      'Office quiz club',
    );
    await tester.tap(find.byKey(const Key('group-dialog-ok')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    final group = (await Backend.instance.myGroups()).single;
    expect(find.text('Office quiz club'), findsWidgets);
    expect(find.byKey(const Key('group-code')), findsOneWidget);
    expect(find.text('Neha D. (you)'), findsOneWidget);
    expect(find.text('Play with your own people'), findsNothing);

    await tester.tap(find.byKey(const Key('group-invite')));
    await tester.pump();
    expect(opened.single.host, 'wa.me');
    expect(opened.single.queryParameters['text'], contains(group.code));

    await tester.tap(find.byKey(const Key('group-leave')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byKey(const Key('group-leave-ok')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Play with your own people'), findsOneWidget);
    expect(await Backend.instance.myGroups(), isEmpty);
  });
}
