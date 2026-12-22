import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';

/// Localized display names for the domain [Emotion] values.
///
/// Kept in the presentation layer so the domain enum stays independent of
/// Flutter and generated localization code.
extension EmotionLocalization on Emotion {
  /// Returns the human-readable name of this emotion in the language of
  /// [l10n] (English, Russian or Ukrainian).
  String label(AppLocalizations l10n) {
    return switch (this) {
      Emotion.happy => l10n.emotionHappy,
      Emotion.sad => l10n.emotionSad,
      Emotion.angry => l10n.emotionAngry,
      Emotion.anxious => l10n.emotionAnxious,
      Emotion.calm => l10n.emotionCalm,
      Emotion.excited => l10n.emotionExcited,
      Emotion.tired => l10n.emotionTired,
      Emotion.neutral => l10n.emotionNeutral,
    };
  }
}
