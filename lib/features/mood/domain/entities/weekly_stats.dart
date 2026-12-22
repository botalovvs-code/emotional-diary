import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:meta/meta.dart';

/// Aggregated mood metrics for one calendar week.
///
/// A week starts on Monday at 00:00 and ends on the following Monday at 00:00
/// in the local time zone. [weekStart] is inclusive, [weekEnd] is exclusive.
@immutable
class WeeklyStats {
  WeeklyStats({
    required this.weekStart,
    required this.weekEnd,
    required Map<Emotion, int> countByEmotion,
    required double averageIntensity,
  }) : countByEmotion = _normalizeCounts(countByEmotion),
       averageIntensity = _validateAverageIntensity(averageIntensity) {
    if (!weekEnd.isAfter(weekStart)) {
      throw ArgumentError.value(
        weekEnd,
        'weekEnd',
        'The end of the week must be after its start.',
      );
    }
  }

  /// Statistics for an empty week: no entries, zero average intensity and no
  /// dominant emotion.
  factory WeeklyStats.empty({
    required DateTime weekStart,
    required DateTime weekEnd,
  }) {
    return WeeklyStats(
      weekStart: weekStart,
      weekEnd: weekEnd,
      countByEmotion: const <Emotion, int>{},
      averageIntensity: 0,
    );
  }

  /// Builds statistics for the calendar week that contains [referenceDate].
  ///
  /// Only entries whose [MoodEntry.timestamp] falls into
  /// `[weekStart, weekEnd)` are counted; entries outside the week are ignored.
  /// [referenceDate] may be in UTC or local time and is converted to the local
  /// time zone before week boundaries are computed.
  factory WeeklyStats.forWeek(
    DateTime referenceDate,
    Iterable<MoodEntry> entries,
  ) {
    final bounds = weekBoundsFor(referenceDate);
    final counts = <Emotion, int>{
      for (final emotion in Emotion.values) emotion: 0,
    };
    var totalEntries = 0;
    var intensitySum = 0;

    for (final entry in entries) {
      final timestamp = entry.timestamp;
      final isInWeek =
          !timestamp.isBefore(bounds.start) && timestamp.isBefore(bounds.end);
      if (!isInWeek) {
        continue;
      }
      counts[entry.emotion] = counts[entry.emotion]! + 1;
      intensitySum += entry.intensity;
      totalEntries++;
    }

    return WeeklyStats(
      weekStart: bounds.start,
      weekEnd: bounds.end,
      countByEmotion: counts,
      averageIntensity: totalEntries == 0 ? 0 : intensitySum / totalEntries,
    );
  }

  /// Returns the local calendar week `[start, end)` containing [referenceDate].
  ///
  /// [start] is Monday 00:00 and [end] is the next Monday 00:00. Calendar-day
  /// arithmetic is used instead of adding a fixed duration, so weeks with a
  /// daylight-saving transition still start and end at local midnight.
  static ({DateTime start, DateTime end}) weekBoundsFor(
    DateTime referenceDate,
  ) {
    final local = referenceDate.toLocal();
    final start = DateTime(
      local.year,
      local.month,
      local.day - (local.weekday - DateTime.monday),
    );
    final end = DateTime(start.year, start.month, start.day + 7);
    return (start: start, end: end);
  }

  /// First instant of the week (Monday 00:00 local time), inclusive.
  final DateTime weekStart;

  /// First instant after the week (next Monday 00:00 local time), exclusive.
  final DateTime weekEnd;

  /// Number of entries for every emotion. Always contains all eight
  /// [Emotion] values; emotions without entries map to `0`. The map is
  /// unmodifiable.
  final Map<Emotion, int> countByEmotion;

  /// Arithmetic mean of [MoodEntry.intensity] across the week, or `0` when the
  /// week has no entries.
  final double averageIntensity;

  /// Sum of all entries in the week.
  int get totalEntries =>
      countByEmotion.values.fold(0, (sum, count) => sum + count);

  /// Emotion recorded most often during the week, or `null` for an empty week.
  ///
  /// Ties are resolved deterministically by [Emotion] declaration order.
  Emotion? get dominantEmotion {
    Emotion? dominant;
    var highestCount = 0;
    for (final emotion in Emotion.values) {
      final count = countByEmotion[emotion]!;
      if (count > highestCount) {
        highestCount = count;
        dominant = emotion;
      }
    }
    return dominant;
  }

  static Map<Emotion, int> _normalizeCounts(Map<Emotion, int> counts) {
    for (final entry in counts.entries) {
      if (entry.value < 0) {
        throw ArgumentError.value(
          entry.value,
          'countByEmotion[${entry.key.name}]',
          'Emotion counts must not be negative.',
        );
      }
    }
    return Map.unmodifiable(<Emotion, int>{
      for (final emotion in Emotion.values) emotion: counts[emotion] ?? 0,
    });
  }

  static double _validateAverageIntensity(double value) {
    if (value.isNaN || value < 0 || value > MoodEntry.maxIntensity) {
      throw RangeError.range(
        value,
        0,
        MoodEntry.maxIntensity,
        'averageIntensity',
        'Average intensity must be between 0 and ${MoodEntry.maxIntensity}.',
      );
    }
    return value;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is WeeklyStats &&
        other.weekStart == weekStart &&
        other.weekEnd == weekEnd &&
        other.averageIntensity == averageIntensity &&
        _emotionCountsEqual(other.countByEmotion, countByEmotion);
  }

  @override
  int get hashCode => Object.hash(
    weekStart,
    weekEnd,
    averageIntensity,
    Object.hashAll(Emotion.values.map((emotion) => countByEmotion[emotion])),
  );

  static bool _emotionCountsEqual(
    Map<Emotion, int> left,
    Map<Emotion, int> right,
  ) {
    for (final emotion in Emotion.values) {
      if (left[emotion] != right[emotion]) {
        return false;
      }
    }
    return true;
  }

  @override
  String toString() {
    return 'WeeklyStats(weekStart: ${weekStart.toIso8601String()}, '
        'weekEnd: ${weekEnd.toIso8601String()}, totalEntries: $totalEntries, '
        'averageIntensity: $averageIntensity, dominantEmotion: '
        '${dominantEmotion?.name}, countByEmotion: $countByEmotion)';
  }
}
