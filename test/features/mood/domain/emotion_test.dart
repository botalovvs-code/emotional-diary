import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Emotion', () {
    test('contains exactly the eight supported values in a stable order', () {
      expect(Emotion.values, const <Emotion>[
        Emotion.happy,
        Emotion.sad,
        Emotion.angry,
        Emotion.anxious,
        Emotion.calm,
        Emotion.excited,
        Emotion.tired,
        Emotion.neutral,
      ]);
    });

    test('uses lowercase English names that are persisted by drift', () {
      expect(Emotion.values.map((emotion) => emotion.name), const <String>[
        'happy',
        'sad',
        'angry',
        'anxious',
        'calm',
        'excited',
        'tired',
        'neutral',
      ]);
    });
  });
}
