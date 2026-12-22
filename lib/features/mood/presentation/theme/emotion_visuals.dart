import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:material_ui/material_ui.dart';

/// Visual identity (emoji and accent colour) of each domain [Emotion].
///
/// Emoji are rendered with [Text] at an explicit font size, so they work on
/// every platform without bundling an extra font. Colours are used for avatars,
/// selection highlights and the bars of the weekly chart.
extension EmotionVisuals on Emotion {
  /// Emoji shown for this emotion.
  String get emoji {
    return switch (this) {
      Emotion.happy => '😊',
      Emotion.sad => '😢',
      Emotion.angry => '😠',
      Emotion.anxious => '😰',
      Emotion.calm => '😌',
      Emotion.excited => '🤩',
      Emotion.tired => '😴',
      Emotion.neutral => '😐',
    };
  }

  /// Accent colour associated with this emotion.
  Color get color {
    return switch (this) {
      Emotion.happy => const Color(0xFFF2B33D),
      Emotion.sad => const Color(0xFF5B8DEF),
      Emotion.angry => const Color(0xFFE05A5A),
      Emotion.anxious => const Color(0xFF9B6BDB),
      Emotion.calm => const Color(0xFF3FB6A8),
      Emotion.excited => const Color(0xFFE86A9A),
      Emotion.tired => const Color(0xFF7C8DA6),
      Emotion.neutral => const Color(0xFF8E9A9F),
    };
  }
}
