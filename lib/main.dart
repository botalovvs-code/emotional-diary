import 'package:emotional_diary/app/emotional_diary_app.dart';
import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/core/firebase/firebase_bootstrap.dart';
import 'package:emotional_diary/features/mood/data/repositories/drift_mood_repository.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Composition root of the application.
///
/// Firebase is initialized before `runApp` only when configuration is present
/// (native config files on Android/iOS, `FIREBASE_WEB_*` defines on web).
/// Otherwise [FirebaseBootstrap] returns no-op telemetry services and the app
/// keeps working without Firebase.
///
/// The repository is explicitly wired to [DriftMoodRepository] through a
/// [ProviderScope] override. [appDatabaseProvider] owns the database and closes
/// it when the scope is disposed. Tests override the repository, analytics and
/// crash reporting providers with fakes.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final telemetry = await FirebaseBootstrap.initialize();

  runApp(
    ProviderScope(
      overrides: [
        analyticsServiceProvider.overrideWithValue(telemetry.analytics),
        crashReporterProvider.overrideWithValue(telemetry.crashReporter),
        repositoryProvider.overrideWith(
          (ref) => DriftMoodRepository(ref.watch(appDatabaseProvider)),
        ),
      ],
      child: const EmotionalDiaryApp(),
    ),
  );
}
