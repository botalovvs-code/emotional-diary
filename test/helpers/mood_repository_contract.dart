import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/repositories/mood_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// A repository under test together with the callback that releases its
/// resources after each test.
class MoodRepositoryHarness {
  const MoodRepositoryHarness({
    required this.repository,
    required this.dispose,
  });

  final MoodRepository repository;
  final Future<void> Function() dispose;
}

/// Creates a fresh, empty [MoodRepository] for one test.
typedef MoodRepositoryHarnessFactory = Future<MoodRepositoryHarness> Function();

/// Shared behavioural contract executed against both the in-memory fake and
/// the real drift implementation.
///
/// Every test starts with a brand-new repository, so the tests are independent
/// of each other and of execution order.
void runMoodRepositoryContractTests({
  required String name,
  required MoodRepositoryHarnessFactory createHarness,
}) {
  group(name, () {
    late MoodRepository repository;
    late Future<void> Function() dispose;

    setUp(() async {
      final harness = await createHarness();
      repository = harness.repository;
      dispose = harness.dispose;
    });

    tearDown(() async {
      await dispose();
    });

    MoodEntry draft({
      int? id,
      Emotion emotion = Emotion.neutral,
      int intensity = 5,
      String note = '',
      required DateTime timestamp,
    }) {
      return MoodEntry(
        id: id,
        emotion: emotion,
        intensity: intensity,
        note: note,
        timestamp: timestamp,
      );
    }

    group('addEntry', () {
      test('persists every field and returns the generated id', () async {
        final original = draft(
          emotion: Emotion.happy,
          intensity: 7,
          note: 'Sunny day, walked in the park',
          timestamp: DateTime(2026, 3, 10, 9, 15, 30, 123, 456),
        );

        final saved = await repository.addEntry(original);

        expect(saved.id, isNotNull);
        expect(saved.id, greaterThan(0));
        expect(saved.emotion, original.emotion);
        expect(saved.intensity, original.intensity);
        expect(saved.note, original.note);
        expect(saved.timestamp, original.timestamp);
        expect(await repository.getEntries(), <MoodEntry>[saved]);
      });

      test(
        'assigns unique ids and ignores an id supplied by the caller',
        () async {
          final first = await repository.addEntry(
            draft(id: 42, timestamp: DateTime(2026, 3, 10, 10)),
          );
          final second = await repository.addEntry(
            draft(id: 42, timestamp: DateTime(2026, 3, 10, 11)),
          );

          expect(first.id, isNotNull);
          expect(second.id, isNotNull);
          expect(first.id, isNot(42));
          expect(second.id, isNot(42));
          expect(second.id, isNot(first.id));

          final entries = await repository.getEntries();
          expect(
            entries.map((entry) => entry.id),
            containsAll(<int?>[first.id, second.id]),
          );
          expect(entries, hasLength(2));
        },
      );

      test('accepts empty notes and boundary intensities', () async {
        final mild = await repository.addEntry(
          draft(
            emotion: Emotion.calm,
            intensity: MoodEntry.minIntensity,
            timestamp: DateTime(2026, 3, 10, 12),
          ),
        );
        final intense = await repository.addEntry(
          draft(
            emotion: Emotion.angry,
            intensity: MoodEntry.maxIntensity,
            timestamp: DateTime(2026, 3, 10, 13),
          ),
        );

        expect(mild.note, isEmpty);
        expect(mild.intensity, 1);
        expect(intense.intensity, 10);
        expect(await repository.getEntries(), hasLength(2));
      });
    });

    group('getEntries', () {
      test('returns an empty list for an empty database', () async {
        expect(await repository.getEntries(), isEmpty);
      });

      test('orders entries from newest to oldest', () async {
        final oldest = await repository.addEntry(
          draft(emotion: Emotion.sad, timestamp: DateTime(2026, 3, 10, 8)),
        );
        final newest = await repository.addEntry(
          draft(emotion: Emotion.excited, timestamp: DateTime(2026, 3, 12, 18)),
        );
        final middle = await repository.addEntry(
          draft(emotion: Emotion.calm, timestamp: DateTime(2026, 3, 11, 13)),
        );

        final entries = await repository.getEntries();

        expect(entries, <MoodEntry>[newest, middle, oldest]);
      });

      test('treats from and to as inclusive bounds', () async {
        final day9 = DateTime(2026, 3, 9, 12);
        final day10 = DateTime(2026, 3, 10, 12);
        final day11 = DateTime(2026, 3, 11, 12);
        final entry9 = await repository.addEntry(draft(timestamp: day9));
        final entry10 = await repository.addEntry(draft(timestamp: day10));
        final entry11 = await repository.addEntry(draft(timestamp: day11));

        expect(await repository.getEntries(from: day10, to: day11), <MoodEntry>[
          entry11,
          entry10,
        ]);
        expect(await repository.getEntries(from: day10), <MoodEntry>[
          entry11,
          entry10,
        ]);
        expect(await repository.getEntries(to: day10), <MoodEntry>[
          entry10,
          entry9,
        ]);
        expect(await repository.getEntries(from: day10, to: day10), <MoodEntry>[
          entry10,
        ]);
      });

      test('returns an empty list when nothing matches the range', () async {
        await repository.addEntry(draft(timestamp: DateTime(2026, 3, 10, 12)));

        expect(
          await repository.getEntries(
            from: DateTime(2026, 4, 1),
            to: DateTime(2026, 4, 30),
          ),
          isEmpty,
        );
      });

      test('returns an empty list when from is after to', () async {
        await repository.addEntry(draft(timestamp: DateTime(2026, 3, 10, 12)));

        expect(
          await repository.getEntries(
            from: DateTime(2026, 3, 11),
            to: DateTime(2026, 3, 10),
          ),
          isEmpty,
        );
      });

      test('compares UTC and local timestamps as instants', () async {
        final localMoment = DateTime(2026, 3, 10, 12, 30);
        final localEntry = await repository.addEntry(
          draft(emotion: Emotion.happy, timestamp: localMoment),
        );
        final utcEntry = await repository.addEntry(
          draft(
            emotion: Emotion.calm,
            timestamp: localMoment.add(const Duration(hours: 1)).toUtc(),
          ),
        );

        // Querying the UTC representation of a local instant finds the local
        // entry as well as the UTC entry created one hour later.
        final fromUtc = localMoment.toUtc();
        final toUtc = localMoment.add(const Duration(hours: 1)).toUtc();
        final found = await repository.getEntries(from: fromUtc, to: toUtc);
        expect(found, <MoodEntry>[utcEntry, localEntry]);

        // A UTC entry is also found using local bounds.
        final localBounds = await repository.getEntries(
          from: localMoment.add(const Duration(minutes: 59)),
          to: localMoment.add(const Duration(minutes: 61)),
        );
        expect(localBounds, <MoodEntry>[utcEntry]);

        // The exact UTC instant of the local entry is included.
        final exact = await repository.getEntries(from: fromUtc, to: fromUtc);
        expect(exact, <MoodEntry>[localEntry]);
      });
    });

    group('deleteEntry', () {
      test('deletes only the requested entry and reports success', () async {
        final first = await repository.addEntry(
          draft(emotion: Emotion.happy, timestamp: DateTime(2026, 3, 10, 9)),
        );
        final second = await repository.addEntry(
          draft(emotion: Emotion.tired, timestamp: DateTime(2026, 3, 10, 10)),
        );

        final deleted = await repository.deleteEntry(first.id!);

        expect(deleted, isTrue);
        expect(await repository.getEntries(), <MoodEntry>[second]);
      });

      test('returns false for an unknown id', () async {
        final saved = await repository.addEntry(
          draft(timestamp: DateTime(2026, 3, 10, 9)),
        );

        expect(await repository.deleteEntry(saved.id! + 1000), isFalse);
        expect(await repository.getEntries(), hasLength(1));
      });

      test('returns false when the same entry is deleted twice', () async {
        final saved = await repository.addEntry(
          draft(timestamp: DateTime(2026, 3, 10, 9)),
        );

        expect(await repository.deleteEntry(saved.id!), isTrue);
        expect(await repository.deleteEntry(saved.id!), isFalse);
        expect(await repository.getEntries(), isEmpty);
      });
    });

    group('getWeeklyStats', () {
      // 2026-03-09 is a Monday; 2026-03-11 is a Wednesday of the same week.
      final reference = DateTime(2026, 3, 11, 15, 30);
      final weekStart = DateTime(2026, 3, 9);
      final weekEnd = DateTime(2026, 3, 16);

      test('returns zeroed statistics for an empty week', () async {
        final stats = await repository.getWeeklyStats(referenceDate: reference);

        expect(stats.weekStart, weekStart);
        expect(stats.weekEnd, weekEnd);
        expect(stats.totalEntries, 0);
        expect(stats.averageIntensity, 0);
        expect(stats.dominantEmotion, isNull);
        for (final emotion in Emotion.values) {
          expect(stats.countByEmotion[emotion], 0, reason: emotion.name);
        }
      });

      test(
        'aggregates only entries inside the Monday-to-Monday week',
        () async {
          // Previous week's Sunday, one microsecond before this week starts.
          await repository.addEntry(
            draft(
              emotion: Emotion.sad,
              intensity: 10,
              timestamp: DateTime(2026, 3, 8, 23, 59, 59, 999, 999),
            ),
          );
          // Exactly the first instant of the week: included.
          await repository.addEntry(
            draft(emotion: Emotion.happy, intensity: 8, timestamp: weekStart),
          );
          await repository.addEntry(
            draft(
              emotion: Emotion.happy,
              intensity: 4,
              timestamp: DateTime(2026, 3, 11, 8, 30),
            ),
          );
          await repository.addEntry(
            draft(
              emotion: Emotion.calm,
              intensity: 6,
              timestamp: DateTime(2026, 3, 15, 23, 59, 59, 999, 999),
            ),
          );
          // Exactly the first instant of the next week: excluded.
          await repository.addEntry(
            draft(emotion: Emotion.angry, intensity: 9, timestamp: weekEnd),
          );
          await repository.addEntry(
            draft(
              emotion: Emotion.excited,
              intensity: 5,
              timestamp: DateTime(2026, 3, 20, 12),
            ),
          );

          final stats = await repository.getWeeklyStats(
            referenceDate: reference,
          );

          expect(stats.weekStart, weekStart);
          expect(stats.weekEnd, weekEnd);
          expect(stats.totalEntries, 3);
          expect(stats.averageIntensity, 6.0);
          expect(stats.dominantEmotion, Emotion.happy);
          expect(stats.countByEmotion[Emotion.happy], 2);
          expect(stats.countByEmotion[Emotion.calm], 1);
          for (final emotion in Emotion.values) {
            if (emotion != Emotion.happy && emotion != Emotion.calm) {
              expect(stats.countByEmotion[emotion], 0, reason: emotion.name);
            }
          }

          // The boundary entry at weekEnd belongs to the next week.
          final nextWeek = await repository.getWeeklyStats(
            referenceDate: weekEnd.add(const Duration(microseconds: 1)),
          );
          expect(nextWeek.weekStart, weekEnd);
          expect(nextWeek.weekEnd, DateTime(2026, 3, 23));
          expect(nextWeek.totalEntries, 2);
          expect(nextWeek.countByEmotion[Emotion.angry], 1);
          expect(nextWeek.countByEmotion[Emotion.excited], 1);
          expect(nextWeek.averageIntensity, 7.0);
          expect(nextWeek.dominantEmotion, Emotion.angry);
        },
      );

      test(
        'resolves a tie for dominantEmotion by Emotion declaration order',
        () async {
          await repository.addEntry(
            draft(emotion: Emotion.calm, intensity: 7, timestamp: reference),
          );
          await repository.addEntry(
            draft(emotion: Emotion.happy, intensity: 3, timestamp: reference),
          );

          final stats = await repository.getWeeklyStats(
            referenceDate: reference,
          );

          expect(stats.countByEmotion[Emotion.calm], 1);
          expect(stats.countByEmotion[Emotion.happy], 1);
          // happy is declared before calm, so it wins the tie regardless of
          // insertion order or intensity.
          expect(stats.dominantEmotion, Emotion.happy);
        },
      );

      test('counts UTC timestamps by the local calendar week', () async {
        await repository.addEntry(
          draft(
            emotion: Emotion.happy,
            intensity: 5,
            timestamp: weekStart.toUtc(),
          ),
        );
        await repository.addEntry(
          draft(
            emotion: Emotion.calm,
            intensity: 5,
            timestamp: DateTime(2026, 3, 15, 23, 59).toUtc(),
          ),
        );
        // First instant of the next local week, expressed in UTC.
        await repository.addEntry(
          draft(emotion: Emotion.sad, intensity: 5, timestamp: weekEnd.toUtc()),
        );
        // Last instant of the previous local week, expressed in UTC.
        await repository.addEntry(
          draft(
            emotion: Emotion.angry,
            intensity: 5,
            timestamp: weekStart
                .subtract(const Duration(microseconds: 1))
                .toUtc(),
          ),
        );

        final stats = await repository.getWeeklyStats(referenceDate: reference);

        expect(stats.totalEntries, 2);
        expect(stats.countByEmotion[Emotion.happy], 1);
        expect(stats.countByEmotion[Emotion.calm], 1);
        expect(stats.countByEmotion[Emotion.sad], 0);
        expect(stats.countByEmotion[Emotion.angry], 0);
        expect(stats.averageIntensity, 5.0);
        expect(stats.dominantEmotion, Emotion.happy);
      });

      test(
        'accepts a UTC reference date and converts it to local time',
        () async {
          await repository.addEntry(
            draft(emotion: Emotion.excited, intensity: 9, timestamp: reference),
          );

          final localStats = await repository.getWeeklyStats(
            referenceDate: reference,
          );
          final utcStats = await repository.getWeeklyStats(
            referenceDate: reference.toUtc(),
          );

          expect(utcStats, localStats);
          expect(utcStats.weekStart, weekStart);
          expect(utcStats.weekEnd, weekEnd);
        },
      );

      test('uses the current week when referenceDate is omitted', () async {
        final now = DateTime.now();
        await repository.addEntry(
          draft(emotion: Emotion.neutral, intensity: 6, timestamp: now),
        );

        final stats = await repository.getWeeklyStats();

        expect(stats.totalEntries, 1);
        expect(stats.dominantEmotion, Emotion.neutral);
        expect(stats.averageIntensity, 6.0);
      });

      test('does not count deleted entries', () async {
        final saved = await repository.addEntry(
          draft(emotion: Emotion.angry, intensity: 8, timestamp: reference),
        );
        await repository.deleteEntry(saved.id!);

        final stats = await repository.getWeeklyStats(referenceDate: reference);

        expect(stats.totalEntries, 0);
        expect(stats.dominantEmotion, isNull);
        expect(stats.averageIntensity, 0);
      });
    });
  });
}
