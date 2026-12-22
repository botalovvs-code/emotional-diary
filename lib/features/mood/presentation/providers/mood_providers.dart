import 'package:emotional_diary/core/database/app_database.dart';
import 'package:emotional_diary/features/mood/data/repositories/drift_mood_repository.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/domain/repositories/mood_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the single [AppDatabase] instance of the app.
///
/// The database is closed automatically when the provider is disposed. Tests
/// can override this provider with an in-memory database (or override
/// [repositoryProvider] directly).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Provides the [MoodRepository] used by the presentation layer.
///
/// Production uses [DriftMoodRepository]; tests override this provider with an
/// in-memory fake or [DriftMoodRepository] over an in-memory database.
final repositoryProvider = Provider<MoodRepository>((ref) {
  return DriftMoodRepository(ref.watch(appDatabaseProvider));
});

/// Loads all mood entries, newest first.
///
/// After mutating entries through [repositoryProvider], invalidate this
/// provider (`ref.invalidate(entriesProvider)`) so listeners reload the list.
final entriesProvider = FutureProvider<List<MoodEntry>>((ref) async {
  final repository = ref.watch(repositoryProvider);
  return repository.getEntries();
});

/// Loads aggregated statistics for the current calendar week.
///
/// Like [entriesProvider], invalidate it after entries are added or deleted.
final weeklyStatsProvider = FutureProvider<WeeklyStats>((ref) async {
  final repository = ref.watch(repositoryProvider);
  return repository.getWeeklyStats();
});
