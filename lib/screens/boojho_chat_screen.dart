import 'dart:math';

import 'package:flutter/material.dart';

import '../data/daily_quiz.dart' show shuffleAnswers;
import '../data/quiz_questions.dart';
import '../services/backend.dart';
import '../services/boojho_brain.dart';
import '../services/boojho_ears.dart';
import '../services/boojho_voice.dart';
import '../services/lesson_finder.dart';
import '../services/library_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/back_circle_button.dart';
import '../widgets/boojho.dart';
import '../l10n/language.dart';
import 'lesson_screen.dart';

/// One message in the chat.
class _Message {
  _Message.boojho(this.text, {this.lesson}) : fromBoojho = true, quiz = null;
  _Message.user(this.text) : fromBoojho = false, quiz = null, lesson = null;
  _Message.quiz(QuizQuestion this.quiz)
    : fromBoojho = true,
      text = quiz.question,
      lesson = null;

  final bool fromBoojho;
  final String text;

  /// The lesson Boojho's answer comes from ("Read the lesson" link).
  final LessonMatch? lesson;

  /// Set when Boojho asks a quiz question in the chat.
  final QuizQuestion? quiz;

  /// Which answer was tapped, for quiz messages.
  int? picked;
}

/// Chat with Boojho: ask a question, and he answers (out loud too).
class BoojhoChatScreen extends StatefulWidget {
  const BoojhoChatScreen({super.key, this.firstQuestion, this.brain});

  /// A question to ask straight away (e.g. typed on Home).
  final String? firstQuestion;

  /// Boojho's brain (tests can pass their own).
  final BoojhoBrain? brain;

  @override
  State<BoojhoChatScreen> createState() => _BoojhoChatScreenState();
}

class _BoojhoChatScreenState extends State<BoojhoChatScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  late final BoojhoBrain _brain = widget.brain ?? BoojhoBrain();
  final BoojhoVoice _voice = BoojhoVoice.instance;
  final _input = TextEditingController();
  final _scroll = ScrollController();

  final List<_Message> _messages = [
    _Message.boojho(
      tr(
        'Namaste! Ask me anything: history, geography, current affairs. '
        'What are you curious about?',
      ),
    ),
  ];

  /// What the last answer was about, for the three quick buttons:
  /// lessons from the Library, or one of Boojho's own GK facts.
  List<LessonMatch> _lessons = const [];
  KnowledgeItem? _topic;
  bool _thinking = false; // shows "…" while Boojho "thinks"

  /// True when the last question was SPOKEN (🎤): then Boojho reads his
  /// answers out loud, even if "Boojho talks by himself" is off.
  bool _voiceChat = false;
  final BoojhoEars _ears = BoojhoEars.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final first = widget.firstQuestion?.trim() ?? '';
      if (first.isNotEmpty) {
        _ask(first);
      } else {
        _voice.say(_messages.first.text);
      }
    });
  }

  @override
  void dispose() {
    _ears.cancel();
    _voice.stop();
    _clock.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Adds Boojho's reply after a short pause, so it feels like he thinks.
  Future<void> _reply(_Message message, {bool pause = true}) async {
    setState(() => _thinking = true);
    _scrollToEnd();
    if (pause) await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _thinking = false;
      _messages.add(message);
    });
    _scrollToEnd();
    if (_voiceChat) {
      _voice.sayNow(message.text);
    } else {
      _voice.say(message.text);
    }
  }

  /// The 🎤 button: listens to the question, shows the words in the box
  /// as they are heard, and sends them when the user stops talking.
  /// Tapping it again while listening stops and sends.
  Future<void> _listen() async {
    if (_ears.isListening.value) {
      await _ears.stop();
      return;
    }
    await _voice.stop(); // so the microphone doesn't hear Boojho
    _input.clear();
    final ok = await _ears.listen(
      language: Language.current.value,
      onWords: (words, done) {
        if (!mounted) return;
        _input.text = words;
        if (!done) return;
        if (words.trim().isEmpty) {
          _didNotHear();
        } else {
          _voiceChat = true;
          _ask(words, byVoice: true);
        }
      },
      onEnd: () {
        if (mounted && _input.text.trim().isEmpty) _didNotHear();
      },
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Boojho can’t hear you. Please allow the microphone for JaKnow in your phone’s settings.',
            ),
          ),
        ),
      );
    }
  }

  void _didNotHear() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(tr('I didn’t hear anything. Tap 🎤 and try again.')),
        ),
      );
  }

  void _ask(String question, {bool byVoice = false}) {
    final text = question.trim();
    if (text.isEmpty) return;
    _voiceChat = byVoice;
    _input.clear();
    setState(() => _messages.add(_Message.user(text)));

    final chat = BoojhoBrain.smallTalk(text);
    if (chat != null) {
      _reply(_Message.boojho(chat));
      return;
    }
    _answer(text);
  }

  /// The chat so far, for the AI (not the greeting or quiz questions).
  List<(bool, String)> _history() => [
    for (final m in _messages.skip(1))
      if (m.quiz == null) (m.fromBoojho, m.text),
  ];

  /// Answers [question]: the AI answers from the best matching lessons,
  /// or from the lessons of the last answer (a follow-up such as "who was
  /// his wife?"), or from general knowledge when no lesson fits. Without
  /// the AI, Boojho reads out the best lesson's sentences, or his own GK
  /// facts, or says "I don't know".
  Future<void> _answer(String question) async {
    setState(() => _thinking = true);
    _scrollToEnd();
    var found = const <LessonMatch>[];
    try {
      found = LessonFinder.find(
        question,
        await LibraryService.instance.courses(),
      );
    } catch (_) {}
    final fact = _brain.find(question);
    // No new lesson: keep talking about the last one (follow-ups).
    final send = found.isNotEmpty ? found : _lessons;
    final history = _history();
    final ai = await Backend.instance.askBoojho(
      question: question,
      language: Language.current.value,
      lessonIds: [for (final m in send) m.lesson.id],
      history: history.take(history.length - 1).toList(),
    );
    if (!mounted) return;
    if (ai != null) {
      _lessons = send;
      _topic = null;
      _general = !ai.fromLesson;
      _reply(
        _Message.boojho(
          ai.text,
          lesson: ai.fromLesson && send.isNotEmpty ? send.first : null,
        ),
      );
      return;
    }
    // No AI right now.
    _general = false;
    if (found.isEmpty) {
      _topic = fact;
      _lessons = const [];
      _reply(_Message.boojho(fact?.answer ?? BoojhoBrain.dontKnow));
      return;
    }
    _lessons = found;
    _topic = null;
    final best = found.first;
    // One of Boojho's own facts if it fits, else the lesson's sentences
    // that best match the question.
    final answer =
        fact?.answer ?? LessonFinder.bestSentences(question, best.lesson);
    if (fact != null) _topic = fact;
    _reply(_Message.boojho(answer, lesson: best), pause: true);
  }

  /// True when the last answer came from the AI's general knowledge (not
  /// from a lesson): "Explain simply" / "Tell me more" ask the AI again.
  bool _general = false;

  /// "Explain simply" / "Tell me more" can ask the AI about the last answer.
  bool get _canFollowUp => _topic == null && (_lessons.isNotEmpty || _general);

  /// A follow-up ("Explain simply", "Tell me more") about the last answer,
  /// asked to the AI; [offline] is used when the AI can't answer.
  Future<void> _followUp(String request, String offline) async {
    setState(() => _thinking = true);
    _scrollToEnd();
    final history = _history();
    final ai = await Backend.instance.askBoojho(
      question: request,
      language: Language.current.value,
      lessonIds: [for (final m in _lessons) m.lesson.id],
      history: history.take(history.length - 1).toList(),
    );
    if (!mounted) return;
    final lesson = _lessons.isEmpty
        ? null
        : ai == null || ai.fromLesson
        ? _lessons.first
        : null;
    _reply(
      _Message.boojho(ai?.text ?? offline, lesson: lesson),
      pause: ai == null,
    );
  }

  // ---------- The three quick buttons ----------

  void _quizMe() {
    setState(() => _messages.add(_Message.user(tr('Quiz me on this'))));
    final lessonQuiz = _topic == null && _lessons.isNotEmpty
        ? _lessons.first.lesson.quiz
        : const <QuizQuestion>[];
    _reply(
      _Message.quiz(
        // Answers mixed up, so the right one isn't always A.
        shuffleAnswers(
          lessonQuiz.isNotEmpty
              ? (lessonQuiz.toList()..shuffle()).first
              : _topic?.quiz ?? _brain.randomQuiz(),
          Random(),
        ),
      ),
    );
  }

  /// Said when the AI can't be reached for a general follow-up.
  String get _aiAway => tr(
    'I can’t think that through right now. Please try again in a little while!',
  );

  void _explainSimply() {
    setState(() => _messages.add(_Message.user(tr('Explain simply'))));
    if (_canFollowUp) {
      _followUp(
        'Please explain that more simply, in very easy words.',
        _lessons.isEmpty ? _aiAway : _lessons.first.lesson.remember,
      );
      return;
    }
    _reply(
      _Message.boojho(
        _topic?.simple ??
            tr('Ask me a question first, then I can explain it simply!'),
      ),
    );
  }

  void _tellMeMore() {
    setState(() => _messages.add(_Message.user(tr('Tell me more'))));
    if (_canFollowUp) {
      _followUp(
        'Please tell me more about that, with other details.',
        _lessons.isEmpty
            ? _aiAway
            : _lessons.first.lesson.keyPoints.skip(2).join(' '),
      );
      return;
    }
    _reply(
      _Message.boojho(
        _topic?.more ??
            tr('Ask me a question first, then I can tell you more!'),
      ),
    );
  }

  void _answerQuiz(_Message message, int option) {
    if (message.picked != null) return;
    final q = message.quiz!;
    setState(() => message.picked = option);
    final verdict = option == q.correctIndex
        ? '${tr('Correct!')} ${q.explanation}'
        : '${tr('Not quite. The answer is {answer}.', {'answer': q.correctAnswer})} '
              '${q.explanation}';
    _reply(_Message.boojho(verdict));
  }

  void _openLesson(LessonMatch match) {
    _voice.stop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            LessonScreen(lessons: match.course.lessons, index: match.index),
      ),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _Header(
            animation: _clock,
            // Boojho thinks (a "…" bubble) while the answer is on its way.
            thinking: _thinking,
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: ListView.separated(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                itemCount: _messages.length + (_thinking ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, i) {
                  if (i == _messages.length) {
                    return _BoojhoBubble(
                      animation: _clock,
                      child: const _Dots(),
                    );
                  }
                  final m = _messages[i];
                  if (!m.fromBoojho) return _UserBubble(text: m.text);
                  return _BoojhoBubble(
                    animation: _clock,
                    child: m.quiz == null
                        ? _AnswerText(
                            text: m.text,
                            lesson: m.lesson,
                            onRead: m.lesson == null
                                ? null
                                : () => _openLesson(m.lesson!),
                            onListen: i == 0
                                ? null
                                : () {
                                    _voice.sayNow(m.text);
                                  },
                          )
                        : _QuizInChat(
                            message: m,
                            onPick: (option) => _answerQuiz(m, option),
                          ),
                  );
                },
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
              child: Column(
                children: [
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        _QuickButton(
                          label: tr('Quiz me on this'),
                          onTap: _quizMe,
                        ),
                        const SizedBox(width: 9),
                        _QuickButton(
                          label: tr('Explain simply'),
                          onTap: _explainSimply,
                        ),
                        const SizedBox(width: 9),
                        _QuickButton(
                          label: tr('Tell me more'),
                          onTap: _tellMeMore,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _ears.isListening,
                      builder: (context, listening, _) => _InputRow(
                        controller: _input,
                        listening: listening,
                        onSend: () {
                          if (listening) _ears.cancel();
                          _ask(_input.text);
                        },
                        onMic: _listen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Header ----------

class _Header extends StatelessWidget {
  const _Header({
    required this.animation,
    required this.onBack,
    this.thinking = false,
  });

  final bool thinking;

  final Animation<double> animation;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final voice = BoojhoVoice.instance;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.track)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: Row(
            children: [
              BackCircleButton(onPressed: onBack),
              const SizedBox(width: 12),
              ValueListenableBuilder<bool>(
                valueListenable: voice.isSpeaking,
                builder: (context, speaking, _) => BoojhoAvatar(
                  animation: animation,
                  isSpeaking: speaking,
                  mood: thinking ? BoojhoMood.thinking : BoojhoMood.normal,
                  size: 48,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Boojho'),
                      style: AppTextStyles.cardTitle.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      tr('Your AI guide'),
                      style: AppTextStyles.subtitle.copyWith(fontSize: 13.5),
                    ),
                  ],
                ),
              ),
              // Mute / unmute Boojho's voice.
              ValueListenableBuilder<bool>(
                valueListenable: voice.isMuted,
                builder: (context, muted, _) => Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.cream,
                    border: Border.all(color: AppColors.line, width: 1.2),
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 22,
                    color: AppColors.indigo,
                    tooltip: muted ? tr('Unmute Boojho') : tr('Mute Boojho'),
                    icon: Icon(
                      muted
                          ? Icons.volume_off_outlined
                          : Icons.volume_up_outlined,
                    ),
                    onPressed: () => voice.setMuted(!muted),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Messages ----------

/// Boojho's face on the left and a white bubble.
class _BoojhoBubble extends StatelessWidget {
  const _BoojhoBubble({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BoojhoAvatar(animation: animation, size: 36),
        const SizedBox(width: 10),
        Flexible(
          child: Container(
            margin: const EdgeInsets.only(right: 20),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(24),
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: child,
          ),
        ),
      ],
    );
  }
}

class _AnswerText extends StatelessWidget {
  const _AnswerText({
    required this.text,
    required this.onListen,
    this.lesson,
    this.onRead,
  });

  final String text;

  /// The lesson the answer comes from, with its "Read the lesson" link.
  final LessonMatch? lesson;
  final VoidCallback? onRead;

  /// null = no "Listen" link (Boojho's greeting, like the design).
  final VoidCallback? onListen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: AppTextStyles.speech.copyWith(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            height: 1.38,
          ),
        ),
        if (lesson != null) ...[
          const SizedBox(height: 6),
          Text(
            tr('From the lesson: {title}', {'title': lesson!.lesson.title}),
            style: AppTextStyles.label.copyWith(fontSize: 12),
          ),
        ],
        if (onListen != null || onRead != null) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            children: [
              if (onListen != null)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 34),
                    foregroundColor: AppColors.indigo,
                  ),
                  onPressed: onListen,
                  icon: const Icon(Icons.volume_up_outlined, size: 20),
                  label: Text(
                    tr('Listen'),
                    style: AppTextStyles.link.copyWith(fontSize: 14),
                  ),
                ),
              if (onRead != null)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 34),
                    foregroundColor: AppColors.indigo,
                  ),
                  onPressed: onRead,
                  icon: const Icon(Icons.menu_book_outlined, size: 20),
                  label: Text(
                    tr('Read the lesson →'),
                    style: AppTextStyles.link.copyWith(fontSize: 14),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A quiz question inside the chat, with tappable answers.
class _QuizInChat extends StatelessWidget {
  const _QuizInChat({required this.message, required this.onPick});

  final _Message message;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final q = message.quiz!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('QUICK QUESTION'),
          style: AppTextStyles.label.copyWith(letterSpacing: 1),
        ),
        const SizedBox(height: 6),
        Text(
          q.question,
          style: AppTextStyles.cardTitle.copyWith(fontSize: 15.5, height: 1.3),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < q.options.length; i++) ...[
          _ChatOption(
            text: q.options[i],
            state: message.picked == null
                ? null
                : i == q.correctIndex
                ? true
                : i == message.picked
                ? false
                : null,
            onTap: () => onPick(i),
          ),
          const SizedBox(height: 7),
        ],
      ],
    );
  }
}

class _ChatOption extends StatelessWidget {
  const _ChatOption({
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String text;

  /// null = not marked, true = right answer, false = wrong pick.
  final bool? state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border) = switch (state) {
      true => (AppColors.successLight, AppColors.success),
      false => (AppColors.errorLight, AppColors.error),
      null => (AppColors.cream, AppColors.line),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: state == null ? 1 : 1.6),
        ),
        child: Text(
          text,
          style: AppTextStyles.cardBody.copyWith(
            fontSize: 14.5,
            color: AppColors.ink,
            fontWeight: state == null ? FontWeight.w600 : FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// The user's message: indigo bubble on the right.
class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(left: 40),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.indigo,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(6),
          ),
        ),
        child: Text(
          text,
          style: AppTextStyles.speech.copyWith(
            color: AppColors.white,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            height: 1.38,
          ),
        ),
      ),
    );
  }
}

/// "…" while Boojho is thinking.
class _Dots extends StatelessWidget {
  const _Dots();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: AppColors.muted,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------- Bottom: quick buttons and the input ----------

class _QuickButton extends StatelessWidget {
  const _QuickButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const StadiumBorder(),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: ShapeDecoration(
          color: AppColors.card,
          shape: StadiumBorder(
            side: BorderSide(color: AppColors.line, width: 1.2),
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
          ),
        ),
      ),
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.controller,
    required this.onSend,
    required this.onMic,
    this.listening = false,
  });

  final TextEditingController controller;
  final bool listening;
  final VoidCallback onSend;
  final VoidCallback onMic;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            style: AppTextStyles.fieldText,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => onSend(),
            decoration: InputDecoration(
              hintText: listening
                  ? tr('Listening… ask your question')
                  : tr('Ask Boojho anything'),
              contentPadding: const EdgeInsets.fromLTRB(18, 15, 4, 15),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(5),
                child: Material(
                  // Red while the microphone is on.
                  color: listening ? AppColors.error : AppColors.cream,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const Key('chat-mic'),
                    customBorder: const CircleBorder(),
                    onTap: onMic,
                    child: Tooltip(
                      message: listening
                          ? tr('Stop listening')
                          : tr('Speak to Boojho'),
                      child: SizedBox.square(
                        dimension: 40,
                        child: Icon(
                          listening
                              ? Icons.mic_rounded
                              : Icons.mic_none_rounded,
                          color: listening ? AppColors.white : AppColors.ink,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Material(
          color: AppColors.inkSurface,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onSend,
            child: Tooltip(
              message: tr('Send'),
              child: SizedBox.square(
                dimension: 52,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
