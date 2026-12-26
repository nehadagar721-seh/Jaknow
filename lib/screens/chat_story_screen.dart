import 'dart:async';

import 'package:flutter/material.dart';

import '../data/chat_stories.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/boojho.dart';
import 'story_screen.dart';

/// The top-bar colours of the chat stories.
const List<Color> chatColours = [
  Color(0xFF7A2E1E),
  Color(0xFF8A5A1E),
  Color(0xFF1F6B5E),
  Color(0xFF6B2F7A),
  Color(0xFF2F4FA3),
];

/// One bubble on the screen.
class _Bubble {
  const _Bubble(this.kind, this.text, {this.fromMe = false});

  final ChatKind kind;
  final String text;
  final bool fromMe;
}

/// 💬 A "You were there" chat story: someone from history texts you.
/// Their messages arrive one by one ("typing…"); at a choice you tap a
/// reply and they answer it. Boojho adds "Real fact" cards. At the end:
/// "Read the lesson →" pops with 'lesson'.
class ChatStoryScreen extends StatefulWidget {
  const ChatStoryScreen({super.key, required this.story});

  final ChatStory story;

  /// How long "typing…" shows before a message (tests make it short).
  static Duration typingTime(String text) =>
      Duration(milliseconds: (500 + text.length * 14).clamp(700, 1700).toInt());

  @override
  State<ChatStoryScreen> createState() => _ChatStoryScreenState();
}

class _ChatStoryScreenState extends State<ChatStoryScreen> {
  final BoojhoVoice _voice = BoojhoVoice.instance;
  final ScrollController _scroll = ScrollController();
  final List<_Bubble> _shown = [];
  Timer? _timer;

  /// The next line of the story to show.
  int _pos = 0;

  /// Whose "typing…" is showing (null = nobody's).
  ChatKind? _typing;

  /// The choice waiting for your tap.
  ChatLine? _choice;

  bool get _finished => _pos >= _lines.length && _typing == null;

  List<ChatLine> get _lines => widget.story.lines;

  @override
  void initState() {
    super.initState();
    _voice.stop();
    _next();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    _voice.stop();
    super.dispose();
  }

  /// Shows the next line: a date at once, a message after "typing…",
  /// or stops at a choice.
  void _next() {
    if (!mounted) return;
    if (_pos >= _lines.length) {
      setState(() {});
      SeenStories.markSeen(widget.story.id);
      _scrollDown();
      return;
    }
    final line = _lines[_pos];
    switch (line.kind) {
      case ChatKind.day:
        setState(() {
          _shown.add(_Bubble(line.kind, line.text));
          _pos++;
        });
        _next();
      case ChatKind.choice:
        setState(() {
          _choice = line;
        });
        _scrollDown();
      case ChatKind.them:
      case ChatKind.fact:
        _type(line.kind, line.text, () => _pos++);
    }
  }

  /// "typing…" for a moment, then the bubble.
  void _type(ChatKind kind, String text, VoidCallback after) {
    setState(() {
      _typing = kind;
    });
    _scrollDown();
    _timer = Timer(ChatStoryScreen.typingTime(text), () {
      if (!mounted) return;
      setState(() {
        _typing = null;
        _shown.add(_Bubble(kind, text));
        after();
      });
      _scrollDown();
      _next();
    });
  }

  void _pick(ChatOption option) {
    setState(() {
      _choice = null;
      _shown.add(_Bubble(ChatKind.them, option.ask, fromMe: true));
      _pos++;
    });
    _type(ChatKind.them, option.reply, () {});
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    return Scaffold(
      backgroundColor: AppColors.isDark
          ? const Color(0xFF15161F)
          : const Color(0xFFEFE7D4),
      body: Column(
        children: [
          _TopBar(story: story),
          Expanded(
            child: ListView(
              key: const Key('chat-list'),
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
              children: [
                for (final b in _shown) _bubble(b),
                if (_typing != null)
                  _TypingBubble(boojho: _typing == ChatKind.fact),
              ],
            ),
          ),
          _bottom(),
        ],
      ),
    );
  }

  Widget _bubble(_Bubble b) {
    switch (b.kind) {
      case ChatKind.day:
        return _DayChip(text: b.text);
      case ChatKind.fact:
        return _FactCard(
          text: b.text,
          onListen: () {
            _voice.sayNow(b.text);
          },
        );
      case ChatKind.them:
      case ChatKind.choice:
        return _MessageBubble(text: b.text, fromMe: b.fromMe);
    }
  }

  Widget _bottom() {
    final choice = _choice;
    Widget? child;
    if (choice != null) {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('YOUR REPLY'),
            style: AppTextStyles.label.copyWith(
              color: AppColors.muted,
              fontSize: 11.5,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < choice.options.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _ReplyButton(
              key: Key('chat-option-$i'),
              text: choice.options[i].ask,
              onTap: () => _pick(choice.options[i]),
            ),
          ],
        ],
      );
    } else if (_finished) {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr('Story finished! 🎉'),
            textAlign: TextAlign.center,
            style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: const Key('chat-lesson'),
            onPressed: () => Navigator.of(context).pop('lesson'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.indigo,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              tr('Read the lesson →'),
              style: AppTextStyles.button.copyWith(color: AppColors.white),
            ),
          ),
          TextButton(
            key: const Key('chat-close'),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(tr('Close'), style: AppTextStyles.link),
          ),
        ],
      );
    }
    if (child == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          child: child,
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.story});

  final ChatStory story;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: chatColours[story.colour % chatColours.length],
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 12, 10),
          child: Row(
            children: [
              IconButton(
                key: const Key('chat-back'),
                tooltip: tr('Close'),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.white,
                ),
              ),
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  shape: BoxShape.circle,
                ),
                child: Text(story.avatar, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardTitle.copyWith(
                        color: AppColors.white,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      story.place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white.withValues(alpha: 0.8),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.card.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMuted.copyWith(fontSize: 12),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.text, required this.fromMe});

  final String text;
  final bool fromMe;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(16);
    return Align(
      alignment: fromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 220),
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - t)),
            child: child,
          ),
        ),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: fromMe
                ? (AppColors.isDark
                      ? const Color(0xFF4A3B12)
                      : const Color(0xFFFFE6A8))
                : AppColors.card,
            borderRadius: BorderRadius.only(
              topLeft: fromMe ? r : const Radius.circular(4),
              topRight: fromMe ? const Radius.circular(4) : r,
              bottomLeft: r,
              bottomRight: r,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 2),
            ],
          ),
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(fontSize: 15, height: 1.35),
          ),
        ),
      ),
    );
  }
}

/// Boojho's "Real fact" card, with a speaker to hear it.
class _FactCard extends StatelessWidget {
  const _FactCard({required this.text, required this.onListen});

  final String text;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.indigo, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipOval(
            child: Container(
              width: 34,
              height: 34,
              color: AppColors.amber,
              child: Image.asset(Boojho.faceImage, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Real fact · Boojho'),
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.indigo,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: tr('Read aloud'),
            onPressed: onListen,
            icon: Icon(
              Icons.volume_up_rounded,
              color: AppColors.indigo,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.boojho});

  final bool boojho;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        key: const Key('chat-typing'),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: boojho
              ? Border.all(color: AppColors.indigo, width: 1.5)
              : null,
        ),
        child: Text(
          boojho ? tr('Boojho is typing…') : tr('typing…'),
          style: AppTextStyles.bodyMuted.copyWith(
            fontSize: 13,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
}

class _ReplyButton extends StatelessWidget {
  const _ReplyButton({super.key, required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.indigo, width: 2),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Text(
            '“$text”',
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.indigo,
              fontSize: 14.5,
            ),
          ),
        ),
      ),
    );
  }
}
