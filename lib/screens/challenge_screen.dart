import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/challenge.dart';
import '../data/quiz_questions.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho.dart';
import '../widgets/confetti_burst.dart';

enum _Stage { menu, enterCode, ready, playing, result }

/// ⚔️ Challenge a friend: play 10 quick questions against the clock, then
/// send the score and a code on WhatsApp. The friend types the code here,
/// gets the same questions and sees who won. Practice only: no XP.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key});

  /// Opens a link (WhatsApp). Tests replace it.
  static Future<bool> Function(Uri uri) openLink = (uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  /// The WhatsApp link that starts a message with [text] (the user picks
  /// who to send it to).
  static Uri whatsAppLink(String text) =>
      Uri.https('wa.me', '/', {'text': text});

  /// How long a right/wrong answer shows before the next question.
  static const Duration answerPause = Duration(milliseconds: 900);

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();
  final BoojhoVoice _voice = BoojhoVoice.instance;
  final TextEditingController _codeField = TextEditingController();

  _Stage _stage = _Stage.menu;

  /// The friend's challenge we're answering (null = starting our own).
  Challenge? _theirs;

  /// The questions being played, and their seed.
  Challenge _game = Challenge.random();
  List<QuizQuestion> _questions = const [];
  int _index = 0;
  int _score = 0;
  int? _picked;
  String? _codeError;
  int _confetti = 0;

  final Stopwatch _watch = Stopwatch();
  Timer? _tick;
  Timer? _next;

  /// Our finished result.
  Challenge? _mine;

  int get _seconds =>
      (_watch.elapsedMilliseconds / 1000).round().clamp(0, challengeMaxSeconds);

  @override
  void dispose() {
    _tick?.cancel();
    _next?.cancel();
    _clock.dispose();
    _codeField.dispose();
    _voice.stop();
    super.dispose();
  }

  void _say(String text) {
    _voice.say(text);
  }

  void _startOwn() {
    _theirs = null;
    _play(Challenge.random());
  }

  void _readCode() {
    final challenge = Challenge.fromCode(_codeField.text);
    if (challenge == null) {
      setState(() {
        _codeError = tr(
          'That code doesn’t look right. Check it and try again.',
        );
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _theirs = challenge;
      _codeError = null;
      _stage = _Stage.ready;
    });
    _say(
      tr('Your friend got {n} out of {total}. Can you beat them?', {
        'n': challenge.score,
        'total': challengeSize,
      }),
    );
  }

  void _play(Challenge game) {
    _voice.stop();
    setState(() {
      _game = game;
      _questions = challengeQuestions(game.seed);
      _index = 0;
      _score = 0;
      _picked = null;
      _mine = null;
      _stage = _Stage.playing;
    });
    _watch
      ..reset()
      ..start();
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _answer(int i) {
    if (_picked != null) return;
    final right = i == _questions[_index].correctIndex;
    setState(() {
      _picked = i;
      if (right) {
        _score++;
        _confetti++;
      }
    });
    if (right) HapticFeedback.lightImpact();
    _next = Timer(ChallengeScreen.answerPause, _nextQuestion);
  }

  void _nextQuestion() {
    if (!mounted) return;
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _picked = null;
      });
      return;
    }
    _watch.stop();
    _tick?.cancel();
    final mine = _game.withResult(_score, _seconds);
    setState(() {
      _mine = mine;
      _stage = _Stage.result;
      if (_score * 2 >= challengeSize) _confetti++;
    });
    final theirs = _theirs;
    if (theirs == null) {
      _say(tr('Now dare a friend to beat you!'));
    } else {
      _say(_verdict(mine, theirs));
    }
  }

  String _verdict(Challenge mine, Challenge theirs) => switch (challengeWinner(
    myScore: mine.score,
    mySeconds: mine.seconds,
    theirScore: theirs.score,
    theirSeconds: theirs.seconds,
  )) {
    1 => tr('You win! 🎉'),
    -1 => tr('Your friend wins this time 😅'),
    _ => tr('It’s a tie! 🤝'),
  };

  String _shareText() {
    final mine = _mine!;
    final theirs = _theirs;
    if (theirs == null) {
      return tr(
        '⚔️ I scored {n}/{total} in {s} seconds in the JaKnow GK challenge! Can you beat me? Open JaKnow → ⚔️ Challenge a friend → “I have a code” and type: {code}',
        {
          'n': mine.score,
          'total': challengeSize,
          's': mine.seconds,
          'code': mine.code,
        },
      );
    }
    final result = switch (challengeWinner(
      myScore: mine.score,
      mySeconds: mine.seconds,
      theirScore: theirs.score,
      theirSeconds: theirs.seconds,
    )) {
      1 => tr('I win! 😎'),
      -1 => tr('You win! 👏'),
      _ => tr('It’s a tie! 🤝'),
    };
    return tr(
      '⚔️ I played your JaKnow challenge: {n}/{total} in {s} seconds (you: {their}/{total} in {theirS} seconds). {result}',
      {
        'n': mine.score,
        'total': challengeSize,
        's': mine.seconds,
        'their': theirs.score,
        'theirS': theirs.seconds,
        'result': result,
      },
    );
  }

  Future<void> _share() async {
    final ok = await ChallengeScreen.openLink(
      ChallengeScreen.whatsAppLink(_shareText()),
    );
    if (!ok && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            tr('Couldn’t open WhatsApp. Copy the code and send it yourself.'),
          ),
        ),
      );
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _shareText()));
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(tr('Copied! Paste it in any chat.'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      BackCircleButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          tr('⚔️ Challenge a friend'),
                          style: AppTextStyles.headingSmall.copyWith(
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _body()),
                ],
              ),
            ),
          ),
          Positioned.fill(child: ConfettiBurst(trigger: _confetti)),
        ],
      ),
    );
  }

  Widget _body() => switch (_stage) {
    _Stage.menu => _menu(),
    _Stage.enterCode => _enterCode(),
    _Stage.ready => _ready(),
    _Stage.playing => _playing(),
    _Stage.result => _result(),
  };

  Widget _boojho(String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ValueListenableBuilder<bool>(
        valueListenable: _voice.isSpeaking,
        builder: (context, speaking, _) =>
            BoojhoAvatar(animation: _clock, isSpeaking: speaking, size: 52),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(text, style: AppTextStyles.speech.copyWith(fontSize: 15)),
        ),
      ),
    ],
  );

  Widget _menu() => ListView(
    children: [
      _boojho(
        tr(
          'Who knows more GK, you or your friend? Answer {total} quick questions, then dare a friend on WhatsApp to beat your score!',
          {'total': challengeSize},
        ),
      ),
      const SizedBox(height: 24),
      _BigButton(
        key: const Key('challenge-start'),
        emoji: '⚔️',
        title: tr('Start a challenge'),
        subtitle: tr('Play first, then send it to a friend'),
        filled: true,
        onTap: _startOwn,
      ),
      const SizedBox(height: 12),
      _BigButton(
        key: const Key('challenge-have-code'),
        emoji: '🔑',
        title: tr('I have a code'),
        subtitle: tr('A friend sent you a challenge'),
        filled: false,
        onTap: () => setState(() {
          _stage = _Stage.enterCode;
        }),
      ),
      const SizedBox(height: 18),
      Text(
        tr('More right answers wins. Same score? The faster one wins.'),
        textAlign: TextAlign.center,
        style: AppTextStyles.bodyMuted.copyWith(fontSize: 13),
      ),
    ],
  );

  Widget _enterCode() => ListView(
    children: [
      _boojho(tr('Type the code your friend sent you.')),
      const SizedBox(height: 20),
      TextField(
        key: const Key('challenge-code-field'),
        controller: _codeField,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        textAlign: TextAlign.center,
        style: AppTextStyles.headingSmall.copyWith(
          fontSize: 24,
          letterSpacing: 2,
        ),
        decoration: InputDecoration(
          hintText: 'ABCD-EFGH-K',
          errorText: _codeError,
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onSubmitted: (_) => _readCode(),
      ),
      const SizedBox(height: 16),
      FilledButton(
        key: const Key('challenge-code-go'),
        onPressed: _readCode,
        style: _filled,
        child: Text(tr('Play'), style: _buttonText),
      ),
    ],
  );

  Widget _ready() {
    final theirs = _theirs!;
    return ListView(
      children: [
        _boojho(
          tr(
            'Your friend got {n} out of {total} in {s} seconds. You get the same questions. Can you beat them?',
            {'n': theirs.score, 'total': challengeSize, 's': theirs.seconds},
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('challenge-go'),
          onPressed: () => _play(theirs),
          style: _filled,
          child: Text(tr('Let’s go! ⚔️'), style: _buttonText),
        ),
      ],
    );
  }

  Widget _playing() {
    final q = _questions[_index];
    return ListView(
      children: [
        Row(
          children: [
            Text(
              tr('Question {n} of {total}', {
                'n': _index + 1,
                'total': _questions.length,
              }),
              style: AppTextStyles.label.copyWith(color: AppColors.muted),
            ),
            const Spacer(),
            Text(
              '⏱️ ${tr('{s} s', {'s': _seconds})}',
              key: const Key('challenge-timer'),
              style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (_index + 1) / _questions.length,
            minHeight: 6,
            color: AppColors.indigo,
            backgroundColor: AppColors.white,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          q.question,
          style: AppTextStyles.headingSmall.copyWith(fontSize: 21, height: 1.3),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < q.options.length; i++) ...[
          _OptionButton(
            key: Key('challenge-option-$i'),
            letter: String.fromCharCode(65 + i),
            text: q.options[i],
            state: _picked == null
                ? _OptionState.plain
                : i == q.correctIndex
                ? _OptionState.right
                : i == _picked
                ? _OptionState.wrong
                : _OptionState.plain,
            onTap: () => _answer(i),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _result() {
    final mine = _mine!;
    final theirs = _theirs;
    return ListView(
      children: [
        Center(
          child: Text(
            theirs == null ? '⚔️' : _verdictEmoji(mine, theirs),
            style: const TextStyle(fontSize: 56),
          ),
        ),
        const SizedBox(height: 8),
        if (theirs != null)
          Text(
            _verdict(mine, theirs),
            key: const Key('challenge-verdict'),
            textAlign: TextAlign.center,
            style: AppTextStyles.display.copyWith(fontSize: 28),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ScoreBox(
                label: tr('You'),
                score: mine.score,
                seconds: mine.seconds,
                highlight: true,
              ),
            ),
            if (theirs != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: _ScoreBox(
                  label: tr('Your friend'),
                  score: theirs.score,
                  seconds: theirs.seconds,
                  highlight: false,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        if (theirs == null) ...[
          Text(
            tr('YOUR CHALLENGE CODE'),
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(
              color: AppColors.muted,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            mine.code,
            key: const Key('challenge-code'),
            textAlign: TextAlign.center,
            style: AppTextStyles.headingSmall.copyWith(
              fontSize: 28,
              letterSpacing: 2,
              color: AppColors.indigo,
            ),
          ),
          const SizedBox(height: 16),
        ],
        FilledButton.icon(
          key: const Key('challenge-share'),
          onPressed: _share,
          style: _filled.copyWith(
            backgroundColor: const WidgetStatePropertyAll(AppColors.whatsApp),
          ),
          icon: const Icon(Icons.chat_rounded, color: AppColors.white),
          label: Text(
            theirs == null
                ? tr('Send on WhatsApp')
                : tr('Tell your friend on WhatsApp'),
            style: _buttonText,
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          key: const Key('challenge-copy'),
          onPressed: _copy,
          child: Text(tr('Copy the message'), style: AppTextStyles.link),
        ),
        TextButton(
          key: const Key('challenge-again'),
          onPressed: _startOwn,
          child: Text(tr('Start a new challenge'), style: AppTextStyles.link),
        ),
      ],
    );
  }

  String _verdictEmoji(Challenge mine, Challenge theirs) =>
      switch (challengeWinner(
        myScore: mine.score,
        mySeconds: mine.seconds,
        theirScore: theirs.score,
        theirSeconds: theirs.seconds,
      )) {
        1 => '🏆',
        -1 => '💪',
        _ => '🤝',
      };

  ButtonStyle get _filled => FilledButton.styleFrom(
    backgroundColor: AppColors.indigo,
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  TextStyle get _buttonText =>
      AppTextStyles.button.copyWith(color: AppColors.white);
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.filled,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = filled ? AppColors.white : AppColors.ink;
    return Material(
      color: filled ? AppColors.indigo : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.cardBorder, width: 1.2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 30)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.cardTitle.copyWith(
                        color: text,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTextStyles.cardBody.copyWith(
                        color: text.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: text, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}

enum _OptionState { plain, right, wrong }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (background, border) = switch (state) {
      _OptionState.right => (AppColors.successLight, AppColors.success),
      _OptionState.wrong => (AppColors.errorLight, AppColors.error),
      _OptionState.plain => (AppColors.white, AppColors.cardBorder),
    };
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border, width: 1.6),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Text(
                letter,
                style: AppTextStyles.cardTitle.copyWith(
                  color: AppColors.indigo,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: AppTextStyles.body.copyWith(fontSize: 15.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  const _ScoreBox({
    required this.label,
    required this.score,
    required this.seconds,
    required this.highlight,
  });

  final String label;
  final int score;
  final int seconds;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: highlight ? AppColors.indigo : AppColors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: AppTextStyles.label.copyWith(
              color: highlight ? AppColors.white : AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$score/$challengeSize',
            style: AppTextStyles.display.copyWith(
              fontSize: 30,
              color: highlight ? AppColors.white : AppColors.ink,
            ),
          ),
          Text(
            tr('{s} seconds', {'s': seconds}),
            style: AppTextStyles.bodyMuted.copyWith(
              color: highlight
                  ? AppColors.white.withValues(alpha: 0.8)
                  : AppColors.muted,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
