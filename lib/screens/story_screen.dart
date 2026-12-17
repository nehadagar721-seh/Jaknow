import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/stories.dart';
import '../l10n/language.dart';
import '../services/boojho_voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Which stories this phone has already watched (grey ring on Home).
class SeenStories {
  SeenStories._();

  static const _key = 'seen_stories';

  /// Kept here too, in case the phone can't save (e.g. in tests).
  static final Set<String> _memory = {};

  static Future<Set<String>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _memory.addAll(prefs.getStringList(_key) ?? const []);
    } catch (_) {}
    return {..._memory};
  }

  static Future<void> markSeen(String id) async {
    _memory.add(id);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, _memory.toList());
    } catch (_) {}
  }
}

/// The background colours of the stories (top → bottom).
const List<List<Color>> storyBackgrounds = [
  [Color(0xFF3236C4), Color(0xFF1A1D6E)],
  [Color(0xFF8E3B46), Color(0xFF4A1C2A)],
  [Color(0xFF1F7A6B), Color(0xFF0F3D3A)],
  [Color(0xFFB4532A), Color(0xFF5A2410)],
  [Color(0xFF5B3FA8), Color(0xFF2A1C5A)],
];

/// 📖 Plays a story: one slide at a time, like the stories on social apps.
/// Tap the right side for the next slide, the left side to go back.
/// Pops with 'lesson' (Read the lesson) or 'quiz' (Take the quiz).
class StoryScreen extends StatefulWidget {
  const StoryScreen({
    super.key,
    required this.title,
    required this.slides,
    this.colour = 0,
    this.storyId,
    this.showLesson = true,
    this.showQuiz = false,
  });

  final String title;
  final List<StorySlide> slides;
  final int colour;

  /// Marked as seen at the end (null = not one of the Home stories).
  final String? storyId;
  final bool showLesson;
  final bool showQuiz;

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  final BoojhoVoice _voice = BoojhoVoice.instance;
  int _index = 0;
  bool _readAloud = false;

  bool get _isLast => _index == widget.slides.length - 1;

  @override
  void initState() {
    super.initState();
    _voice.stop();
    _checkSeen();
  }

  @override
  void dispose() {
    _voice.stop();
    super.dispose();
  }

  void _checkSeen() {
    final id = widget.storyId;
    if (_isLast && id != null) SeenStories.markSeen(id);
  }

  void _go(int step) {
    final next = _index + step;
    if (next < 0) return;
    if (next >= widget.slides.length) return;
    setState(() {
      _index = next;
    });
    _checkSeen();
    if (_readAloud) {
      _voice.say(widget.slides[_index].text);
    } else {
      _voice.stop();
    }
  }

  void _toggleReadAloud() {
    setState(() {
      _readAloud = !_readAloud;
    });
    if (_readAloud) {
      _voice.setMuted(false);
      _voice.say(widget.slides[_index].text);
    } else {
      _voice.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colours = storyBackgrounds[widget.colour % storyBackgrounds.length];
    final slide = widget.slides[_index];
    return Scaffold(
      backgroundColor: colours.last,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colours,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Tap left = back, tap right = next.
              Positioned.fill(
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        key: const Key('story-back'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _go(-1),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: GestureDetector(
                        key: const Key('story-next'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _go(1),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProgressBars(count: widget.slides.length, current: _index),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle.copyWith(
                              color: AppColors.white,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const Key('story-listen'),
                          tooltip: tr('Read aloud'),
                          onPressed: _toggleReadAloud,
                          icon: Icon(
                            _readAloud
                                ? Icons.volume_up_rounded
                                : Icons.volume_off_rounded,
                            color: AppColors.white,
                          ),
                        ),
                        IconButton(
                          key: const Key('story-close'),
                          tooltip: tr('Close'),
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: IgnorePointer(
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Column(
                                key: ValueKey(_index),
                                children: [
                                  Text(
                                    slide.emoji,
                                    style: const TextStyle(fontSize: 72),
                                  ),
                                  const SizedBox(height: 22),
                                  Text(
                                    slide.text,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.display.copyWith(
                                      color: AppColors.white,
                                      fontSize: 24,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_isLast) ...[
                      if (widget.showQuiz)
                        _StoryButton(
                          key: const Key('story-quiz'),
                          label: tr('Take the quiz'),
                          filled: true,
                          onTap: () => Navigator.of(context).pop('quiz'),
                        ),
                      if (widget.showQuiz && widget.showLesson)
                        const SizedBox(height: 10),
                      if (widget.showLesson)
                        _StoryButton(
                          key: const Key('story-lesson'),
                          label: tr('Read the lesson →'),
                          filled: !widget.showQuiz,
                          onTap: () => Navigator.of(context).pop('lesson'),
                        ),
                      if (!widget.showQuiz && !widget.showLesson)
                        _StoryButton(
                          label: tr('Done'),
                          filled: true,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                    ] else
                      Text(
                        tr('Tap to continue'),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.white.withValues(alpha: 0.7),
                          fontSize: 13.5,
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

/// The thin bars at the top: one per slide, filled up to the current one.
class _ProgressBars extends StatelessWidget {
  const _ProgressBars({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 3.5,
              decoration: BoxDecoration(
                color: i <= current
                    ? AppColors.white
                    : AppColors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _StoryButton extends StatelessWidget {
  const _StoryButton({
    super.key,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.amber : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: filled
            ? BorderSide.none
            : const BorderSide(color: AppColors.white, width: 1.5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.button.copyWith(
              color: filled ? AppColors.ink : AppColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
