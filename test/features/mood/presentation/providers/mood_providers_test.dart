import 'package:drift/native.dart';
import 'package:emotional_diary/core/database/app_database.dart';
import 'package:emotional_diary/features/mood/data/repositories/drift_mood_repository.dart';
import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/in_memory_mood_repository.dart';

void main() {
  final now = DateTime.now();

  MoodEntry draft({
    Emotion emotion = Emotion.happy,
    int intensity = 7,
    String note = 'Provider test',
  }) {
    return MoodEntry(
      emotion: emotion,
      intensity: intensity,
      note: note,
      timestamp: now,
    );
  }

  group('mood providers', () {
    test(
      'repositoryProvider builds DriftMoodRepository over appDatabaseProvider',
      () async {
        final database = AppDatabase(NativeDatabase.memory());
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWith((ref) {
              ref.onDispose(database.close);
              return database;
            }),
          ],
        );
        addTearDown(container.dispose);

        final repository = container.read(repositoryProvider);

        expect(repository, isA<DriftMoodRepository>());
        expect(await container.read(entriesProvider.future), isEmpty);
      },
    );

    test(
      'entriesProvider loads entries from the repository newest first',
      () async {
        final repository = InMemoryMoodRepository();
        final container = ProviderContainer(
          overrides: [repositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);

        final older = await repository.addEntry(
          draft(emotion: Emotion.calm)
              .copyWith(timestamp: now.subtract(const Duration(hours: 2))),
        );
        final newer = await repository.addEntry(
          draft(emotion: Emotion.excited),
        );

        final entries = await container.read(entriesProvider.future);

        expect(entries, <MoodEntry>[newer, older]);
      },
    );

    test(
      'entriesProvider reloads after invalidation following addEntry',
      () async {
        final repository = InMemoryMoodRepository();
        final container = ProviderContainer(
          overrides: [repositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);

        expect(await container.read(entriesProvider.future), isEmpty);

        final saved = await container
            .read(repositoryProvider)
            .addEntry(draft());
        container.invalidate(entriesProvider);

        expect(await container.read(entriesProvider.future), <MoodEntry>[
          saved,
        ]);
      },
    );

    test(
      'entriesProvider reloads after invalidation following deleteEntry',
      () async {
        final repository = InMemoryMoodRepository();
        final container = ProviderContainer(
          overrides: [repositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);

        final saved = await repository.addEntry(draft());
        expect(await container.read(entriesProvider.future), <MoodEntry>[
          saved,
        ]);

        final deleted = await container
            .read(repositoryProvider)
            .deleteEntry(saved.id!);
        container.invalidate(entriesProvider);

        expect(deleted, isTrue);
        expect(await container.read(entriesProvider.future), isEmpty);
      },
    );

    test(
      'weeklyStatsProvider exposes statistics for the current week',
      () async {
        final repository = InMemoryMoodRepository();
        final container = ProviderContainer(
          overrides: [repositoryProvider.overrideWithValue(repository)],
        );
        addTearDown(container.dispose);

        final initialStats = await container.read(weeklyStatsProvider.future);
        expect(initialStats, isA<WeeklyStats>());
        expect(initialStats.totalEntries, 0);

        await repository.addEntry(
          draft(emotion: Emotion.anxious, intensity: 4),
        );
        container.invalidate(weeklyStatsProvider);

        final stats = await container.read(weeklyStatsProvider.future);
        expect(stats.totalEntries, 1);
        expect(stats.dominantEmotion, Emotion.anxious);
        expect(stats.averageIntensity, 4.0);
      },
    );

    test(
      'providers work end-to-end with drift over an in-memory database',
      () async {
        final database = AppDatabase(NativeDatabase.memory());
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWith((ref) {
              ref.onDispose(database.close);
              return database;
            }),
          ],
        );
        addTearDown(container.dispose);

        final repository = container.read(repositoryProvider);
        expect(await container.read(entriesProvider.future), isEmpty);

        final saved = await repository.addEntry(
          draft(emotion: Emotion.tired, intensity: 9),
        );
        container.invalidate(entriesProvider);
        container.invalidate(weeklyStatsProvider);

        expect(await container.read(entriesProvider.future), <MoodEntry>[
          saved,
        ]);
        final stats = await container.read(weeklyStatsProvider.future);
        expect(stats.totalEntries, 1);
        expect(stats.dominantEmotion, Emotion.tired);
        expect(stats.averageIntensity, 9.0);
      },
    );
  });
}
