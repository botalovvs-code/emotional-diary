import 'package:emotional_diary/emotional_diary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the public barrel library exposes the core, UI and telemetry API', () {
    final entry = MoodEntry(
      emotion: Emotion.happy,
      intensity: 8,
      note: 'Barrel check',
      timestamp: DateTime(2026, 3, 10, 12),
    );

    expect(entry.copyWith(id: 1).id, 1);
    expect(
      WeeklyStats.forWeek(entry.timestamp, <MoodEntry>[entry]).totalEntries,
      1,
    );
    expect(Emotion.values, hasLength(8));
    expect(Emotion.happy.label, isA<String Function(AppLocalizations)>());
    expect(repositoryProvider, isNotNull);
    expect(entriesProvider, isNotNull);
    expect(weeklyStatsProvider, isNotNull);
    expect(appDatabaseProvider, isNotNull);
    expect(analyticsServiceProvider, isNotNull);
    expect(crashReporterProvider, isNotNull);
    expect(SettingsScreen, isNotNull);
    expect(AppLocalizations.supportedLocales, hasLength(3));
  });
}
