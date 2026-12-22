import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:emotional_diary/core/database/app_database.dart';
import 'package:emotional_diary/features/mood/data/repositories/drift_mood_repository.dart';
import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/mood_repository_contract.dart';

Future<MoodRepositoryHarness> _createDriftHarness() async {
  final database = AppDatabase(NativeDatabase.memory());
  // Force the lazy connection to open so that schema v1 migration runs inside
  // the test's setUp phase.
  await database.customSelect('SELECT 1').get();
  return MoodRepositoryHarness(
    repository: DriftMoodRepository(database),
    dispose: database.close,
  );
}

void main() {
  setUpAll(() {
    // Several tests open sequential AppDatabase instances (for example, after
    // closing and reopening a file). That is intentional here, so silence
    // drift's warning about multiple instances in debug builds.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  tearDownAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = false;
  });

  runMoodRepositoryContractTests(
    name: 'DriftMoodRepository (in-memory SQLite)',
    createHarness: _createDriftHarness,
  );

  group('AppDatabase schema v1', () {
    late AppDatabase database;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await database.close();
    });

    test('reports schema version 1', () {
      expect(database.schemaVersion, 1);
      expect(database.allTables.map((table) => table.actualTableName), <String>[
        'mood_entries',
      ]);
    });

    test(
      'runs the v1 migration on first open and creates table and index',
      () async {
        final versionRow = await database
            .customSelect('PRAGMA user_version')
            .getSingle();
        expect(versionRow.data.values.first, 1);

        final schemaObjects = await database
            .customSelect(
              'SELECT type, name, sql FROM sqlite_master '
              "WHERE name IN ('mood_entries', 'idx_mood_entries_timestamp') "
              'ORDER BY type, name',
            )
            .get();

        expect(schemaObjects, hasLength(2));

        final table = schemaObjects.singleWhere(
          (row) => row.read<String>('name') == 'mood_entries',
        );
        final tableSql = table.read<String>('sql');
        expect(table.read<String>('type'), 'table');
        expect(tableSql, contains('CREATE TABLE "mood_entries"'));
        expect(
          tableSql,
          contains('"id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT'),
        );
        expect(tableSql, contains('"emotion" TEXT NOT NULL'));
        expect(tableSql, contains('"intensity" INTEGER NOT NULL'));
        expect(tableSql, contains('"note" TEXT NOT NULL DEFAULT'));
        expect(tableSql, contains('"timestamp" TEXT NOT NULL'));
        expect(
          tableSql,
          contains('CHECK("intensity" >= 1 AND "intensity" <= 10)'),
        );

        final index = schemaObjects.singleWhere(
          (row) => row.read<String>('name') == 'idx_mood_entries_timestamp',
        );
        expect(index.read<String>('type'), 'index');
        expect(
          index.read<String?>('sql'),
          contains('ON mood_entries (timestamp)'),
        );
      },
    );

    test(
      'opens an already migrated v1 database again without losing data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'emotional_diary_migration_test_',
        );
        addTearDown(() async {
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        });
        final file = File(
          '${directory.path}${Platform.pathSeparator}diary.sqlite',
        );

        final firstConnection = AppDatabase(NativeDatabase(file));
        final saved = await DriftMoodRepository(firstConnection).addEntry(
          MoodEntry(
            emotion: Emotion.calm,
            intensity: 6,
            note: 'Survives reopening',
            timestamp: DateTime(2026, 3, 10, 20, 15),
          ),
        );
        await firstConnection.close();

        final secondConnection = AppDatabase(NativeDatabase(file));
        addTearDown(secondConnection.close);

        final entries = await DriftMoodRepository(secondConnection)
            .getEntries();
        expect(entries, <MoodEntry>[saved]);
      },
    );

    test('enforces the intensity CHECK constraint at database level', () async {
      // The domain model rejects such an entry, so bypass it and write the
      // row through the generated companion directly.
      final insertFuture = database
          .into(database.moodEntries)
          .insert(
            MoodEntriesCompanion.insert(
              emotion: Emotion.happy,
              intensity: 11,
              timestamp: DateTime(2026, 3, 10, 12),
            ),
          );

      await expectLater(insertFuture, throwsA(anything));
      expect(await database.select(database.moodEntries).get(), isEmpty);
    });

    test(
      'reserves all eight emotions in the database and reads them back',
      () async {
        final repository = DriftMoodRepository(database);
        for (final emotion in Emotion.values) {
          await repository.addEntry(
            MoodEntry(
              emotion: emotion,
              intensity: 5,
              timestamp: DateTime(2026, 3, 10, 12),
            ),
          );
        }

        final entries = await repository.getEntries();
        expect(
          entries.map((entry) => entry.emotion),
          unorderedEquals(Emotion.values),
        );

        final raw = await database
            .customSelect('SELECT emotion FROM mood_entries ORDER BY id')
            .get();
        expect(
          raw.map((row) => row.read<String>('emotion')),
          Emotion.values.map((emotion) => emotion.name),
        );
      },
    );

    test(
      'round-trips local and UTC timestamps with microsecond precision',
      () async {
        final repository = DriftMoodRepository(database);
        final local = DateTime(2026, 3, 10, 9, 15, 30, 123, 456);
        final utc = DateTime.utc(2026, 3, 10, 9, 15, 30, 654, 321);

        final savedLocal = await repository.addEntry(
          MoodEntry(emotion: Emotion.calm, intensity: 5, timestamp: local),
        );
        final savedUtc = await repository.addEntry(
          MoodEntry(emotion: Emotion.excited, intensity: 8, timestamp: utc),
        );

        expect(savedLocal.timestamp, local);
        expect(savedLocal.timestamp.isUtc, isFalse);
        expect(savedLocal.timestamp.microsecond, 456);
        expect(savedUtc.timestamp, utc);
        expect(savedUtc.timestamp.isUtc, isTrue);
        expect(savedUtc.timestamp.microsecond, 321);

        final rawRows = await database
            .customSelect(
              'SELECT typeof(timestamp) AS storage_type, timestamp AS raw_timestamp '
              'FROM mood_entries ORDER BY id',
            )
            .get();
        expect(
          rawRows.map((row) => row.read<String>('storage_type')),
          everyElement('text'),
        );
        expect(rawRows.last.read<String>('raw_timestamp'), endsWith('Z'));
      },
    );
  });
}
