import 'package:emotional_diary/app/emotional_diary_app.dart';
import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/in_memory_mood_repository.dart';
import '../../../../helpers/recording_telemetry.dart';

Future<void> _pumpApp(
  WidgetTester tester, {
  AnalyticsService? analytics,
  CrashReporter? crashReporter,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        repositoryProvider.overrideWithValue(InMemoryMoodRepository()),
        if (analytics != null)
          analyticsServiceProvider.overrideWithValue(analytics),
        if (crashReporter != null)
          crashReporterProvider.overrideWithValue(crashReporter),
      ],
      child: const EmotionalDiaryApp(locale: Locale('ru')),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('open-settings-button')));
  await tester.pumpAndSettle();
}

void main() {
  group('SettingsScreen', () {
    testWidgets('shows telemetry status and sends a non-fatal test error', (
      tester,
    ) async {
      final analytics = RecordingAnalyticsService();
      final crashReporter = RecordingCrashReporter();

      await _pumpApp(
        tester,
        analytics: analytics,
        crashReporter: crashReporter,
      );
      await _openSettings(tester);

      expect(find.text('Настройки'), findsOneWidget);
      expect(find.text('Телеметрия'), findsOneWidget);
      expect(find.text('Аналитика'), findsOneWidget);
      expect(find.text('Crashlytics'), findsOneWidget);
      expect(find.text('Подключено'), findsNWidgets(2));
      expect(find.text('Не настроено'), findsNothing);
      expect(find.text('Вызвать ошибку'), findsOneWidget);

      // Cancel does not send anything.
      await tester.tap(find.byKey(const ValueKey<String>('test-error-button')));
      await tester.pumpAndSettle();
      expect(find.text('Вызвать тестовую ошибку?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Отмена'));
      await tester.pumpAndSettle();
      expect(crashReporter.reports, isEmpty);

      // Confirming records one non-fatal error and shows a confirmation.
      await tester.tap(find.byKey(const ValueKey<String>('test-error-button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-test-error-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Тестовая ошибка отправлена в Crashlytics'),
        findsOneWidget,
      );
      expect(crashReporter.reports, hasLength(1));
      expect(crashReporter.reports.single.error, isA<StateError>());
      expect(crashReporter.reports.single.reason, 'settings_test_error');
      expect(crashReporter.reports.single.fatal, isFalse);
      expect(
        crashReporter.reports.single.error.toString(),
        contains('Test error triggered from Settings'),
      );
      expect(find.text('Настройки'), findsOneWidget);
    });

    testWidgets('shows "not configured" and a safe fallback without Firebase', (
      tester,
    ) async {
      // No overrides: default providers are the no-op implementations used
      // when Firebase configuration is absent.
      await _pumpApp(tester);
      await _openSettings(tester);

      expect(find.text('Не настроено'), findsNWidgets(2));
      expect(find.text('Подключено'), findsNothing);

      await tester.tap(find.byKey(const ValueKey<String>('test-error-button')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-test-error-button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Crashlytics не настроен: тестовая ошибка не отправлена.'),
        findsOneWidget,
      );
      expect(find.text('Настройки'), findsOneWidget);
    });

    testWidgets('localizes the screen in English and Ukrainian', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            repositoryProvider.overrideWithValue(InMemoryMoodRepository()),
          ],
          child: const EmotionalDiaryApp(locale: Locale('en')),
        ),
      );
      await tester.pumpAndSettle();
      await _openSettings(tester);

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Telemetry'), findsOneWidget);
      expect(find.text('Trigger test error'), findsOneWidget);
      expect(find.text('Not configured'), findsNWidgets(2));

      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            repositoryProvider.overrideWithValue(InMemoryMoodRepository()),
          ],
          child: const EmotionalDiaryApp(locale: Locale('uk')),
        ),
      );
      await tester.pumpAndSettle();
      await _openSettings(tester);

      expect(find.text('Налаштування'), findsOneWidget);
      expect(find.text('Телеметрія'), findsOneWidget);
      expect(find.text('Викликати помилку'), findsOneWidget);
      expect(find.text('Не налаштовано'), findsNWidgets(2));
    });

    testWidgets('fits a 320dp wide screen without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _pumpApp(
        tester,
        analytics: RecordingAnalyticsService(),
        crashReporter: RecordingCrashReporter(),
      );
      await _openSettings(tester);

      expect(find.text('Настройки'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
