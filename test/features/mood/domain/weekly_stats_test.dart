import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 2026-03-09 is a Monday, 2026-03-11 is a Wednesday, 2026-03-15 is a Sunday.
  final monday = DateTime(2026, 3, 9);
  final nextMonday = DateTime(2026, 3, 16);
  final wednesday = DateTime(2026, 3, 11, 15, 30);

  MoodEntry entry({
    required DateTime timestamp,
    Emotion emotion = Emotion.neutral,
    int intensity = 5,
  }) {
    return MoodEntry(
      emotion: emotion,
      intensity: intensity,
      timestamp: timestamp,
    );
  }

  group('WeeklyStats.weekBoundsFor', () {
    test('returns Monday 00:00 to next Monday 00:00 for a mid-week date', () {
      final bounds = WeeklyStats.weekBoundsFor(wednesday);

      expect(bounds.start, monday);
      expect(bounds.end, nextMonday);
      expect(bounds.start.weekday, DateTime.monday);
      expect(bounds.start.hour, 0);
      expect(bounds.end, DateTime(2026, 3, 16));
    });

    test('returns the same week for Monday, Wednesday and Sunday', () {
      for (final moment in <DateTime>[
        DateTime(2026, 3, 9),
        DateTime(2026, 3, 9, 0, 0, 0, 0, 1),
        DateTime(2026, 3, 11, 23, 59),
        DateTime(2026, 3, 15, 23, 59, 59, 999, 999),
      ]) {
        final bounds = WeeklyStats.weekBoundsFor(moment);
        expect(bounds.start, monday, reason: moment.toIso8601String());
        expect(bounds.end, nextMonday, reason: moment.toIso8601String());
      }
    });

    test('moves to the next week on Monday 00:00', () {
      final bounds = WeeklyStats.weekBoundsFor(nextMonday);

      expect(bounds.start, nextMonday);
      expect(bounds.end, DateTime(2026, 3, 23));
    });

    test('handles the turn of the year', () {
      // 2026-12-31 is a Thursday; the week starts on Monday 2026-12-28.
      final bounds = WeeklyStats.weekBoundsFor(DateTime(2026, 12, 31, 12));

      expect(bounds.start, DateTime(2026, 12, 28));
      expect(bounds.end, DateTime(2027, 1, 4));
    });

    test('converts a UTC reference date to local time first', () {
      final localBounds = WeeklyStats.weekBoundsFor(wednesday);
      final utcBounds = WeeklyStats.weekBoundsFor(wednesday.toUtc());

      expect(utcBounds.start, localBounds.start);
      expect(utcBounds.end, localBounds.end);
      expect(utcBounds.start.isUtc, isFalse);
    });
  });

  group('WeeklyStats.empty', () {
    test('has zeroed counts, zero average and no dominant emotion', () {
      final stats = WeeklyStats.empty(weekStart: monday, weekEnd: nextMonday);

      expect(stats.weekStart, monday);
      expect(stats.weekEnd, nextMonday);
      expect(stats.totalEntries, 0);
      expect(stats.averageIntensity, 0);
      expect(stats.dominantEmotion, isNull);
      expect(stats.countByEmotion.keys, unorderedEquals(Emotion.values));
      expect(stats.countByEmotion.values, everyElement(0));
    });
  });

  group('WeeklyStats.forWeek', () {
    test('produces the same result as empty for an empty list', () {
      final stats = WeeklyStats.forWeek(wednesday, const <MoodEntry>[]);

      expect(stats, WeeklyStats.empty(weekStart: monday, weekEnd: nextMonday));
      expect(
        stats.hashCode,
        WeeklyStats.empty(weekStart: monday, weekEnd: nextMonday).hashCode,
      );
    });

    test('counts only entries in [weekStart, weekEnd)', () {
      final entries = <MoodEntry>[
        // Previous week.
        entry(
          timestamp: monday.subtract(const Duration(microseconds: 1)),
          emotion: Emotion.sad,
          intensity: 10,
        ),
        // First instant of the week.
        entry(timestamp: monday, emotion: Emotion.happy, intensity: 8),
        entry(
          timestamp: DateTime(2026, 3, 11, 8, 30),
          emotion: Emotion.happy,
          intensity: 4,
        ),
        // Last instant of the week.
        entry(
          timestamp: nextMonday.subtract(const Duration(microseconds: 1)),
          emotion: Emotion.calm,
          intensity: 6,
        ),
        // Next week and later.
        entry(timestamp: nextMonday, emotion: Emotion.angry, intensity: 9),
        entry(
          timestamp: DateTime(2026, 3, 20, 12),
          emotion: Emotion.excited,
          intensity: 5,
        ),
      ];

      final stats = WeeklyStats.forWeek(wednesday, entries);

      expect(stats.weekStart, monday);
      expect(stats.weekEnd, nextMonday);
      expect(stats.totalEntries, 3);
      expect(stats.averageIntensity, 6.0);
      expect(stats.dominantEmotion, Emotion.happy);
      expect(stats.countByEmotion, <Emotion, int>{
        Emotion.happy: 2,
        Emotion.sad: 0,
        Emotion.angry: 0,
        Emotion.anxious: 0,
        Emotion.calm: 1,
        Emotion.excited: 0,
        Emotion.tired: 0,
        Emotion.neutral: 0,
      });
    });

    test('counts UTC entries against local week boundaries', () {
      final entries = <MoodEntry>[
        entry(timestamp: monday.toUtc(), emotion: Emotion.calm, intensity: 4),
        entry(
          timestamp: DateTime(2026, 3, 15, 23, 59).toUtc(),
          emotion: Emotion.calm,
          intensity: 6,
        ),
        entry(
          timestamp: nextMonday.toUtc(),
          emotion: Emotion.angry,
          intensity: 9,
        ),
      ];

      final stats = WeeklyStats.forWeek(wednesday, entries);

      expect(stats.totalEntries, 2);
      expect(stats.countByEmotion[Emotion.calm], 2);
      expect(stats.countByEmotion[Emotion.angry], 0);
      expect(stats.averageIntensity, 5.0);
      expect(stats.dominantEmotion, Emotion.calm);
    });

    test('computes the arithmetic mean of intensities', () {
      final stats = WeeklyStats.forWeek(wednesday, <MoodEntry>[
        entry(timestamp: monday, emotion: Emotion.anxious, intensity: 3),
        entry(timestamp: wednesday, emotion: Emotion.anxious, intensity: 7),
        entry(
          timestamp: DateTime(2026, 3, 13, 20),
          emotion: Emotion.tired,
          intensity: 10,
        ),
      ]);

      expect(stats.totalEntries, 3);
      expect(stats.averageIntensity, closeTo(20 / 3, 1e-12));
      expect(stats.dominantEmotion, Emotion.anxious);
    });

    test('resolves ties by Emotion declaration order', () {
      // happy (index 0) and calm (index 4) both have one entry.
      final happyAndCalm = WeeklyStats.forWeek(wednesday, <MoodEntry>[
        entry(timestamp: wednesday, emotion: Emotion.calm, intensity: 9),
        entry(timestamp: wednesday, emotion: Emotion.happy, intensity: 2),
      ]);
      expect(happyAndCalm.dominantEmotion, Emotion.happy);

      // excited (index 5), tired (index 6) and neutral (index 7) are tied.
      final excitedTiredNeutral = WeeklyStats.forWeek(wednesday, <MoodEntry>[
        entry(timestamp: wednesday, emotion: Emotion.neutral, intensity: 9),
        entry(timestamp: wednesday, emotion: Emotion.tired, intensity: 9),
        entry(timestamp: wednesday, emotion: Emotion.excited, intensity: 2),
      ]);
      expect(excitedTiredNeutral.dominantEmotion, Emotion.excited);
    });

    test('returns an unmodifiable count map', () {
      final stats = WeeklyStats.forWeek(wednesday, const <MoodEntry>[]);

      expect(
        () => stats.countByEmotion[Emotion.happy] = 100,
        throwsUnsupportedError,
      );
    });

    test('returns week boundaries in local time even for a UTC reference', () {
      final stats = WeeklyStats.forWeek(wednesday.toUtc(), const <MoodEntry>[]);

      expect(stats.weekStart, monday);
      expect(stats.weekEnd, nextMonday);
      expect(stats.weekStart.isUtc, isFalse);
      expect(stats.weekEnd.isUtc, isFalse);
    });
  });

  group('WeeklyStats constructor validation', () {
    test('fills missing emotions with zero and copies the input map', () {
      final source = <Emotion, int>{Emotion.happy: 2};
      final stats = WeeklyStats(
        weekStart: monday,
        weekEnd: nextMonday,
        countByEmotion: source,
        averageIntensity: 5,
      );

      // Mutating the source map after construction has no effect.
      source[Emotion.sad] = 99;

      expect(stats.countByEmotion[Emotion.happy], 2);
      expect(stats.countByEmotion[Emotion.sad], 0);
      expect(stats.countByEmotion.keys, unorderedEquals(Emotion.values));
    });

    test('totalEntries is the sum of all emotion counts', () {
      final stats = WeeklyStats(
        weekStart: monday,
        weekEnd: nextMonday,
        countByEmotion: const <Emotion, int>{
          Emotion.happy: 2,
          Emotion.sad: 3,
          Emotion.tired: 1,
        },
        averageIntensity: 5,
      );

      expect(stats.totalEntries, 6);
    });

    test('rejects a week end that is not after the week start', () {
      expect(
        () => WeeklyStats.empty(weekStart: monday, weekEnd: monday),
        throwsArgumentError,
      );
      expect(
        () => WeeklyStats.empty(
          weekStart: monday,
          weekEnd: monday.subtract(const Duration(days: 1)),
        ),
        throwsArgumentError,
      );
    });

    test('rejects negative emotion counts', () {
      expect(
        () => WeeklyStats(
          weekStart: monday,
          weekEnd: nextMonday,
          countByEmotion: const <Emotion, int>{Emotion.happy: -1},
          averageIntensity: 5,
        ),
        throwsArgumentError,
      );
    });

    test('rejects an average intensity outside 0..10', () {
      for (final invalid in const <double>[-0.1, 10.1, double.nan]) {
        expect(
          () => WeeklyStats(
            weekStart: monday,
            weekEnd: nextMonday,
            countByEmotion: const <Emotion, int>{},
            averageIntensity: invalid,
          ),
          throwsRangeError,
          reason: 'averageIntensity $invalid must be rejected',
        );
      }
    });

    test('accepts boundary average intensities', () {
      final zero = WeeklyStats(
        weekStart: monday,
        weekEnd: nextMonday,
        countByEmotion: const <Emotion, int>{},
        averageIntensity: 0,
      );
      final ten = WeeklyStats(
        weekStart: monday,
        weekEnd: nextMonday,
        countByEmotion: const <Emotion, int>{Emotion.angry: 1},
        averageIntensity: 10,
      );

      expect(zero.averageIntensity, 0);
      expect(ten.averageIntensity, 10);
    });
  });

  group('WeeklyStats equality', () {
    test('is value-based', () {
      final first = WeeklyStats(
        weekStart: monday,
        weekEnd: nextMonday,
        countByEmotion: const <Emotion, int>{Emotion.happy: 2, Emotion.calm: 1},
        averageIntensity: 6,
      );
      final second = WeeklyStats(
        weekStart: DateTime(2026, 3, 9),
        weekEnd: DateTime(2026, 3, 16),
        countByEmotion: const <Emotion, int>{Emotion.calm: 1, Emotion.happy: 2},
        averageIntensity: 6.0,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first.toString(), contains('totalEntries: 3'));
      expect(first.toString(), contains('dominantEmotion: happy'));
    });

    test('detects differences in every field', () {
      final stats = WeeklyStats(
        weekStart: monday,
        weekEnd: nextMonday,
        countByEmotion: const <Emotion, int>{Emotion.happy: 2},
        averageIntensity: 6,
      );

      expect(
        stats,
        isNot(
          WeeklyStats(
            weekStart: monday.add(const Duration(days: 1)),
            weekEnd: nextMonday,
            countByEmotion: const <Emotion, int>{Emotion.happy: 2},
            averageIntensity: 6,
          ),
        ),
      );
      expect(
        stats,
        isNot(
          WeeklyStats(
            weekStart: monday,
            weekEnd: nextMonday.add(const Duration(days: 1)),
            countByEmotion: const <Emotion, int>{Emotion.happy: 2},
            averageIntensity: 6,
          ),
        ),
      );
      expect(
        stats,
        isNot(
          WeeklyStats(
            weekStart: monday,
            weekEnd: nextMonday,
            countByEmotion: const <Emotion, int>{Emotion.happy: 3},
            averageIntensity: 6,
          ),
        ),
      );
      expect(
        stats,
        isNot(
          WeeklyStats(
            weekStart: monday,
            weekEnd: nextMonday,
            countByEmotion: const <Emotion, int>{Emotion.happy: 2},
            averageIntensity: 7,
          ),
        ),
      );
      expect(stats, isNot(<String, Object?>{'weekStart': monday}));
    });
  });
}
