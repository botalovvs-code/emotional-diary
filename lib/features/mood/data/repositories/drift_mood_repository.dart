import 'package:drift/drift.dart';

import 'package:emotional_diary/core/database/app_database.dart';
import 'package:emotional_diary/features/mood/data/mappers/mood_entry_mapper.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/domain/repositories/mood_repository.dart';

/// [MoodRepository] backed by the drift/SQLite database [AppDatabase].
class DriftMoodRepository implements MoodRepository {
  DriftMoodRepository(this._database);

  final AppDatabase _database;

  @override
  Future<MoodEntry> addEntry(MoodEntry entry) async {
    // The companion intentionally omits `id`: SQLite assigns a new one even if
    // the incoming domain object carried an identifier.
    final row = await _database
        .into(_database.moodEntries)
        .insertReturning(
          MoodEntriesCompanion.insert(
            emotion: entry.emotion,
            intensity: entry.intensity,
            note: Value(entry.note),
            timestamp: entry.timestamp,
          ),
        );
    return row.toDomain();
  }

  @override
  Future<List<MoodEntry>> getEntries({DateTime? from, DateTime? to}) async {
    if (from != null && to != null && to.isBefore(from)) {
      return const <MoodEntry>[];
    }

    final query = _database.select(_database.moodEntries);
    if (from != null) {
      query.where((row) => row.timestamp.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query.where((row) => row.timestamp.isSmallerOrEqualValue(to));
    }

    final rows = await query.get();
    final entries = rows.map((row) => row.toDomain()).toList()
      ..sort((left, right) {
        // Timestamps are stored as ISO-8601 text and may carry different UTC
        // offsets (drift keeps local and UTC values as they are). SQL ordering
        // on the raw text would be lexicographic and therefore wrong for mixed
        // offsets, so the final ordering is done on DateTime instants.
        final byTimestamp = right.timestamp.compareTo(left.timestamp);
        if (byTimestamp != 0) {
          return byTimestamp;
        }
        return right.id!.compareTo(left.id!);
      });
    return List<MoodEntry>.unmodifiable(entries);
  }

  @override
  Future<bool> deleteEntry(int id) async {
    final deletedRows = await (_database.delete(
      _database.moodEntries,
    )..where((row) => row.id.equals(id))).go();
    return deletedRows > 0;
  }

  @override
  Future<WeeklyStats> getWeeklyStats({DateTime? referenceDate}) async {
    final reference = referenceDate ?? DateTime.now();
    final bounds = WeeklyStats.weekBoundsFor(reference);

    final query = _database.select(_database.moodEntries)
      ..where(
        (row) =>
            row.timestamp.isBiggerOrEqualValue(bounds.start) &
            row.timestamp.isSmallerThanValue(bounds.end),
      );

    final rows = await query.get();
    return WeeklyStats.forWeek(reference, rows.map((row) => row.toDomain()));
  }
}
