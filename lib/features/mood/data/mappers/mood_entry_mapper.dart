import 'package:emotional_diary/core/database/app_database.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';

/// Maps a drift row of `mood_entries` to the domain entity [MoodEntry].
extension MoodEntryRowMapper on MoodEntryRow {
  MoodEntry toDomain() {
    return MoodEntry(
      id: id,
      emotion: emotion,
      intensity: intensity,
      note: note,
      timestamp: timestamp,
    );
  }
}
