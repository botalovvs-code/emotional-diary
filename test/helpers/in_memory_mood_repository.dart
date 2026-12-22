import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/domain/repositories/mood_repository.dart';

/// In-memory fake of [MoodRepository] for fast, isolated unit tests.
///
/// It follows the same contract as the drift implementation: ids are assigned
/// sequentially starting at 1, returned lists are ordered newest first and are
/// unmodifiable, UTC/local timestamps are compared as instants, and weekly
/// statistics are delegated to [WeeklyStats.forWeek].
class InMemoryMoodRepository implements MoodRepository {
  final List<MoodEntry> _entries = <MoodEntry>[];
  int _nextId = 1;

  /// Number of entries currently held in memory.
  int get length => _entries.length;

  @override
  Future<MoodEntry> addEntry(MoodEntry entry) async {
    final stored = entry.copyWith(id: _nextId);
    _nextId++;
    _entries.add(stored);
    return stored;
  }

  @override
  Future<List<MoodEntry>> getEntries({DateTime? from, DateTime? to}) async {
    if (from != null && to != null && to.isBefore(from)) {
      return const <MoodEntry>[];
    }

    final result =
        _entries.where((entry) {
          final isAfterFrom = from == null || !entry.timestamp.isBefore(from);
          final isBeforeTo = to == null || !entry.timestamp.isAfter(to);
          return isAfterFrom && isBeforeTo;
        }).toList()..sort((left, right) {
          final byTimestamp = right.timestamp.compareTo(left.timestamp);
          if (byTimestamp != 0) {
            return byTimestamp;
          }
          return right.id!.compareTo(left.id!);
        });

    return List<MoodEntry>.unmodifiable(result);
  }

  @override
  Future<bool> deleteEntry(int id) async {
    final previousLength = _entries.length;
    _entries.removeWhere((entry) => entry.id == id);
    return _entries.length < previousLength;
  }

  @override
  Future<WeeklyStats> getWeeklyStats({DateTime? referenceDate}) async {
    return WeeklyStats.forWeek(referenceDate ?? DateTime.now(), _entries);
  }
}
