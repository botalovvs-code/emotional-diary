import 'package:emotional_diary/app/emotional_diary_app.dart';
import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/domain/repositories/mood_repository.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/in_memory_mood_repository.dart';
import '../../../../helpers/recording_telemetry.dart';

class _FailingAddMoodRepository implements MoodRepository {
  final InMemoryMoodRepository _delegate = InMemoryMoodRepository();

  @override
  Future<MoodEntry> addEntry(MoodEntry entry) {
    return Future<MoodEntry>.error(StateError('addEntry failed'));
  }

  @override
  Future<bool> deleteEntry(int id) => _delegate.deleteEntry(id);

  @override
  Future<List<MoodEntry>> getEntries({DateTime? from, DateTime? to}) {
    return _delegate.getEntries(from: from, to: to);
  }

  @override
  Future<WeeklyStats> getWeeklyStats({DateTime? referenceDate}) {
    return _delegate.getWeeklyStats(referenceDate: referenceDate);
  }
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required MoodRepository repository,
  required RecordingAnalyticsService analytics,
  RecordingCrashReporter? crashReporter,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        repositoryProvider.overrideWithValue(repository),
        analyticsServiceProvider.overrideWithValue(analytics),
        if (crashReporter != null)
          crashReporterProvider.overrideWithValue(crashReporter),
      ],
      child: const EmotionalDiaryApp(locale: Locale('ru')),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Analytics integration', () {
    testWidgets('logs app_opened once and weekly_report_viewed on tab visits', (
      tester,
    ) async {
      final repository = InMemoryMoodRepository();
      final analytics = RecordingAnalyticsService();

      await _pumpApp(tester, repository: repository, analytics: analytics);

      expect(analytics.events, <String>[AnalyticsEvents.appOpened]);

      // Opening the report tab logs a view exactly once.
      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(analytics.events, <String>[
        AnalyticsEvents.appOpened,
        AnalyticsEvents.weeklyReportViewed,
      ]);

      // Other tabs do not produce report views.
      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      expect(analytics.events, <String>[
        AnalyticsEvents.appOpened,
        AnalyticsEvents.weeklyReportViewed,
      ]);

      // Re-opening the report logs another view.
      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(
        analytics.events.where(
          (event) => event == AnalyticsEvents.weeklyReportViewed,
        ),
        hasLength(2),
      );
    });

    testWidgets('logs mood_added with emotion and intensity after saving', (
      tester,
    ) async {
      final repository = InMemoryMoodRepository();
      final analytics = RecordingAnalyticsService();

      await _pumpApp(tester, repository: repository, analytics: analytics);

      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('emotion-happy')));
      await tester.pump();

      expect(analytics.moodAdded, isEmpty);

      final slider = tester.widget<Slider>(
        find.byKey(const ValueKey<String>('intensity-slider')),
      );
      slider.onChanged!(8);
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const ValueKey<String>('save-entry-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('save-entry-button')));
      await tester.pumpAndSettle();

      expect(analytics.events, <String>[
        AnalyticsEvents.appOpened,
        AnalyticsEvents.moodAdded,
      ]);
      expect(analytics.moodAdded, hasLength(1));
      expect(analytics.moodAdded.single.emotion, Emotion.happy);
      expect(analytics.moodAdded.single.intensity, 8);
      expect(await repository.getEntries(), hasLength(1));
    });

    testWidgets('logs mood_deleted only after a confirmed deletion', (
      tester,
    ) async {
      final repository = InMemoryMoodRepository();
      final analytics = RecordingAnalyticsService();
      final saved = await repository.addEntry(
        MoodEntry(
          emotion: Emotion.sad,
          intensity: 4,
          timestamp: DateTime.now(),
        ),
      );

      await _pumpApp(tester, repository: repository, analytics: analytics);

      final deleteButton = find.byKey(
        ValueKey<String>('delete-entry-${saved.id}'),
      );

      // Cancelling the dialog must not produce an event.
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Отмена'));
      await tester.pumpAndSettle();
      expect(analytics.events, isNot(contains(AnalyticsEvents.moodDeleted)));

      // Confirming logs mood_deleted once.
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-delete-button')),
      );
      await tester.pumpAndSettle();

      expect(
        analytics.events.where((event) => event == AnalyticsEvents.moodDeleted),
        hasLength(1),
      );
      expect(await repository.getEntries(), isEmpty);
    });

    testWidgets(
      'records a non-fatal error and no mood_added when saving fails',
      (tester) async {
        final repository = _FailingAddMoodRepository();
        final analytics = RecordingAnalyticsService();
        final crashReporter = RecordingCrashReporter();

        await _pumpApp(
          tester,
          repository: repository,
          analytics: analytics,
          crashReporter: crashReporter,
        );

        await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('emotion-calm')));
        await tester.pump();
        await tester.ensureVisible(
          find.byKey(const ValueKey<String>('save-entry-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('save-entry-button')),
        );
        await tester.pumpAndSettle();

        expect(analytics.events, isNot(contains(AnalyticsEvents.moodAdded)));
        expect(crashReporter.reports, hasLength(1));
        expect(crashReporter.reports.single.error, isA<StateError>());
        expect(crashReporter.reports.single.reason, 'add_mood_failed');
        expect(crashReporter.reports.single.fatal, isFalse);
        expect(find.text('Как вы себя чувствуете?'), findsOneWidget);
      },
    );
  });
}
