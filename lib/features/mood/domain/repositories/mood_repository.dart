import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';

/// Persistence boundary for mood entries.
///
/// The domain and presentation layers depend only on this abstraction. The
/// data layer provides `DriftMoodRepository`, while tests can substitute a
/// lightweight in-memory implementation.
abstract interface class MoodRepository {
  /// Persists [entry] and returns the stored entry with its generated
  /// [MoodEntry.id].
  ///
  /// Every call inserts a new row. If [entry] already carries an `id`, that
  /// value is ignored and a fresh identifier is assigned by the repository.
  Future<MoodEntry> addEntry(MoodEntry entry);

  /// Returns entries ordered from newest to oldest.
  ///
  /// [from] and [to] are inclusive bounds on the instant represented by
  /// [MoodEntry.timestamp]; either bound may be omitted for an open-ended
  /// range. UTC and local `DateTime` values are compared as instants, not as
  /// wall-clock values. If [from] is after [to], the result is empty.
  Future<List<MoodEntry>> getEntries({DateTime? from, DateTime? to});

  /// Deletes the entry with the given [id].
  ///
  /// Returns `true` if an entry was deleted and `false` if no entry with that
  /// id existed.
  Future<bool> deleteEntry(int id);

  /// Aggregates entries of the local calendar week containing [referenceDate].
  ///
  /// The week runs from Monday 00:00 (inclusive) to the next Monday 00:00
  /// (exclusive). When [referenceDate] is omitted, the current time is used.
  /// See [WeeklyStats.forWeek] for the aggregation rules.
  Future<WeeklyStats> getWeeklyStats({DateTime? referenceDate});
}
