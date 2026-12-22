import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';

part 'app_database.g.dart';
part 'tables/mood_entries_table.dart';

/// The application database.
///
/// Pass an explicit [QueryExecutor] (for example `NativeDatabase.memory()`)
/// in tests. Without an argument the database file is opened in the default
/// application support directory via `drift_flutter`.
@DriftDatabase(tables: [MoodEntries])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) async {
        // Schema v1: create the initial mood_entries table and its indexes.
        await migrator.createAll();
      },
      onUpgrade: (migrator, from, to) async {
        // v1 is the first schema version, so there is nothing to upgrade yet.
        // Future versions must add explicit, sequential migration steps here
        // and increment [schemaVersion].
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'emotional_diary',
      web: DriftWebOptions(
        // Both files live in `web/` and are ignored on native platforms.
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}
