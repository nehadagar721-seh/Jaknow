import '../l10n/language.dart';
import 'lessons.dart';

/// One slide of a story: a big emoji and a few lines.
class StorySlide {
  const StorySlide(this.emoji, this.text);

  final String emoji;
  final String text;
}

/// Any lesson as a story: its title, each key point, then "Remember".
List<StorySlide> storyFromLesson(Lesson lesson) {
  const emojis = ['💡', '🔎', '📌', '🧭', '⭐', '🗝️', '🎯', '📍'];
  return [
    StorySlide('📖', lesson.title),
    for (var i = 0; i < lesson.keyPoints.length; i++)
      StorySlide(emojis[i % emojis.length], lesson.keyPoints[i]),
    StorySlide('🧠', '${tr('Remember:')} ${lesson.remember}'),
  ];
}
