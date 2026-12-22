part of '../app_database.dart';

/// SQL table `mood_entries`: one row per emotional check-in.
///
/// The generated row class is named [MoodEntryRow] to avoid a clash with the
/// domain entity `MoodEntry`.
@TableIndex(name: 'idx_mood_entries_timestamp', columns: {#timestamp})
@DataClassName('MoodEntryRow')
class MoodEntries extends Table {
  /// Auto-incrementing primary key.
  IntColumn get id => integer().autoIncrement()();

  /// Emotion stored by name (for example `happy`), not by ordinal index, so
  /// reordering [Emotion] values cannot silently corrupt existing rows.
  TextColumn get emotion => textEnum<Emotion>()();

  /// Emotion intensity from 1 to 10. Enforced both by the domain model and by
  /// a database CHECK constraint.
  late final Column<int> intensity = integer().check(
    intensity.isBiggerOrEqualValue(1) & intensity.isSmallerOrEqualValue(10),
  )();

  /// Optional free-form note; defaults to an empty string.
  TextColumn get note => text().withDefault(const Constant(''))();

  /// When the emotion was experienced. Stored as an ISO-8601 string in UTC
  /// (configured in `build.yaml`), keeping microsecond precision.
  DateTimeColumn get timestamp => dateTime()();

  @override
  String get tableName => 'mood_entries';
}
