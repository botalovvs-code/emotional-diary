import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/presentation/theme/emotion_visuals.dart';
import 'package:material_ui/material_ui.dart';

/// Circular emoji avatar for an [Emotion].
class EmotionAvatar extends StatelessWidget {
  const EmotionAvatar({super.key, required this.emotion, this.size = 44});

  final Emotion emotion;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: emotion.color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: ExcludeSemantics(
        child: Text(
          emotion.emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: size * 0.52, height: 1),
        ),
      ),
    );
  }
}
