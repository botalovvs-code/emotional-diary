import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final timestamp = DateTime(2026, 3, 10, 9, 30, 15, 250, 500);

  MoodEntry createEntry({
    int? id = 7,
    Emotion emotion = Emotion.calm,
    int intensity = 5,
    String note = 'Morning walk',
    DateTime? timestamp,
  }) {
    return MoodEntry(
      id: id,
      emotion: emotion,
      intensity: intensity,
      note: note,
      timestamp: timestamp ?? DateTime(2026, 3, 10, 9, 30, 15, 250, 500),
    );
  }

  group('MoodEntry', () {
    test('stores all fields', () {
      final entry = createEntry();

      expect(entry.id, 7);
      expect(entry.emotion, Emotion.calm);
      expect(entry.intensity, 5);
      expect(entry.note, 'Morning walk');
      expect(entry.timestamp, timestamp);
      expect(entry.timestamp.microsecond, 500);
    });

    test('id is optional for a not-yet-persisted entry', () {
      final entry = createEntry(id: null);

      expect(entry.id, isNull);
    });

    test('note defaults to an empty string', () {
      final entry = MoodEntry(
        emotion: Emotion.neutral,
        intensity: 3,
        timestamp: timestamp,
      );

      expect(entry.note, isEmpty);
    });

    test('accepts every Emotion value', () {
      for (final emotion in Emotion.values) {
        final entry = createEntry(emotion: emotion);
        expect(entry.emotion, emotion);
      }
    });

    test('accepts boundary intensities 1 and 10', () {
      expect(createEntry(intensity: 1).intensity, 1);
      expect(createEntry(intensity: 10).intensity, 10);
      expect(MoodEntry.minIntensity, 1);
      expect(MoodEntry.maxIntensity, 10);
    });

    test('rejects intensities outside 1..10 with RangeError', () {
      for (final invalid in const <int>[-100, -1, 0, 11, 42]) {
        expect(
          () => createEntry(intensity: invalid),
          throwsA(
            isA<RangeError>()
                .having((error) => error.name, 'name', 'intensity')
                .having((error) => error.invalidValue, 'invalidValue', invalid),
          ),
          reason: 'intensity $invalid must be rejected',
        );
      }
    });

    test('keeps the timestamp exactly as passed, including UTC flag', () {
      final localEntry = createEntry(timestamp: timestamp);
      final utcTimestamp = DateTime.utc(2026, 3, 10, 9, 30, 15, 250, 500);
      final utcEntry = createEntry(timestamp: utcTimestamp);

      expect(localEntry.timestamp, timestamp);
      expect(localEntry.timestamp.isUtc, isFalse);
      expect(utcEntry.timestamp, utcTimestamp);
      expect(utcEntry.timestamp.isUtc, isTrue);
    });

    test('keeps multi-line and Cyrillic notes unchanged', () {
      const note = 'Первая строка\nДругая заметка: спокійно';
      final entry = createEntry(note: note);

      expect(entry.note, note);
    });

    group('copyWith', () {
      test('replaces only the provided fields', () {
        final original = createEntry();
        final newTimestamp = DateTime.utc(2026, 4, 1, 8);
        final copy = original.copyWith(
          emotion: Emotion.excited,
          intensity: 9,
          note: 'Great news',
          timestamp: newTimestamp,
        );

        expect(copy.id, original.id);
        expect(copy.emotion, Emotion.excited);
        expect(copy.intensity, 9);
        expect(copy.note, 'Great news');
        expect(copy.timestamp, newTimestamp);
        // The original value object is not mutated.
        expect(original, createEntry());
      });

      test('can replace the id', () {
        final copy = createEntry(id: null).copyWith(id: 15);

        expect(copy.id, 15);
      });

      test('with no arguments returns an equal entry', () {
        final original = createEntry();
        final copy = original.copyWith();

        expect(copy, original);
        expect(copy.hashCode, original.hashCode);
        expect(identical(copy, original), isFalse);
      });

      test('validates intensity in the same way as the constructor', () {
        final original = createEntry();

        expect(() => original.copyWith(intensity: 0), throwsRangeError);
        expect(() => original.copyWith(intensity: 11), throwsRangeError);
      });
    });

    group('equality', () {
      test('is value-based', () {
        final first = createEntry();
        final second = createEntry();

        expect(first, second);
        expect(first.hashCode, second.hashCode);
        expect(first, isNot(same(second)));
      });

      test('detects a difference in every field', () {
        final base = createEntry();

        expect(base, isNot(createEntry(id: 8)));
        expect(base, isNot(createEntry(id: null)));
        expect(base, isNot(createEntry(emotion: Emotion.sad)));
        expect(base, isNot(createEntry(intensity: 6)));
        expect(base, isNot(createEntry(note: 'Evening walk')));
        expect(
          base,
          isNot(
            createEntry(timestamp: timestamp.add(const Duration(seconds: 1))),
          ),
        );
      });

      test('distinguishes different objects', () {
        expect(createEntry(), isNot(<String, Object?>{'id': 7}));
        expect(createEntry(), isNot('MoodEntry'));
      });
    });

    test('toString includes the identifying fields', () {
      final text = createEntry().toString();

      expect(text, contains('MoodEntry'));
      expect(text, contains('id: 7'));
      expect(text, contains('emotion: calm'));
      expect(text, contains('intensity: 5'));
      expect(text, contains('note: Morning walk'));
      expect(text, contains(timestamp.toIso8601String()));
    });
  });
}
