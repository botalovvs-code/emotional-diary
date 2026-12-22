import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseCrashlytics extends Mock implements FirebaseCrashlytics {}

class _RecordingCrashReporter implements CrashReporter {
  final List<({Object error, StackTrace stack, String? reason, bool fatal})>
  reports = <({Object error, StackTrace stack, String? reason, bool fatal})>[];

  @override
  bool get isEnabled => true;

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    reports.add((
      error: error,
      stack: stackTrace,
      reason: reason,
      fatal: fatal,
    ));
  }
}

void main() {
  group('FirebaseCrashReporter', () {
    test(
      'forwards non-fatal errors to FirebaseCrashlytics.recordError',
      () async {
        final crashlytics = _MockFirebaseCrashlytics();
        final error = StateError('saving the entry failed');
        final stackTrace = StackTrace.current;
        when(
          () => crashlytics.recordError(
            error,
            stackTrace,
            reason: 'add_mood_failed',
            fatal: false,
          ),
        ).thenAnswer((_) async {});
        final reporter = FirebaseCrashReporter(crashlytics);

        expect(reporter.isEnabled, isTrue);
        await reporter.recordError(
          error,
          stackTrace,
          reason: 'add_mood_failed',
          fatal: false,
        );

        verify(
          () => crashlytics.recordError(
            error,
            stackTrace,
            reason: 'add_mood_failed',
            fatal: false,
          ),
        ).called(1);
        verifyNoMoreInteractions(crashlytics);
      },
    );

    test('forwards fatal errors with fatal: true', () async {
      final crashlytics = _MockFirebaseCrashlytics();
      final error = StateError('uncaught async failure');
      final stackTrace = StackTrace.current;
      when(
        () => crashlytics.recordError(
          error,
          stackTrace,
          reason: 'platform_dispatcher_error',
          fatal: true,
        ),
      ).thenAnswer((_) async {});
      final reporter = FirebaseCrashReporter(crashlytics);

      await reporter.recordError(
        error,
        stackTrace,
        reason: 'platform_dispatcher_error',
        fatal: true,
      );

      verify(
        () => crashlytics.recordError(
          error,
          stackTrace,
          reason: 'platform_dispatcher_error',
          fatal: true,
        ),
      ).called(1);
    });
  });

  group('NoOpCrashReporter', () {
    test('is disabled and ignores errors', () async {
      const reporter = NoOpCrashReporter();

      expect(reporter.isEnabled, isFalse);
      await reporter.recordError(
        StateError('ignored'),
        StackTrace.current,
        reason: 'test',
        fatal: false,
      );
    });
  });

  group('configureGlobalErrorHandlers', () {
    test('forwards FlutterError and PlatformDispatcher errors', () async {
      final originalFlutterOnError = FlutterError.onError;
      final originalPlatformOnError = PlatformDispatcher.instance.onError;
      final previousFlutterHandlerCalls = <FlutterErrorDetails>[];

      FlutterError.onError = previousFlutterHandlerCalls.add;
      addTearDown(() {
        FlutterError.onError = originalFlutterOnError;
        PlatformDispatcher.instance.onError = originalPlatformOnError;
      });

      final reporter = _RecordingCrashReporter();
      configureGlobalErrorHandlers(reporter);

      // Framework errors: previous handler is preserved, report is non-fatal.
      final details = FlutterErrorDetails(
        exception: StateError('framework failure'),
        stack: StackTrace.current,
        context: ErrorDescription('while testing error forwarding'),
      );
      FlutterError.onError!(details);
      await Future<void>.delayed(Duration.zero);

      expect(previousFlutterHandlerCalls, <FlutterErrorDetails>[details]);
      expect(reporter.reports, hasLength(1));
      expect(reporter.reports.single.error, same(details.exception));
      expect(reporter.reports.single.stack, same(details.stack));
      expect(reporter.reports.single.reason, contains('while testing'));
      expect(reporter.reports.single.fatal, isFalse);

      // Uncaught asynchronous errors: fatal and handled (returns true).
      final asyncError = StateError('uncaught async failure');
      final asyncStack = StackTrace.current;
      final handled = PlatformDispatcher.instance.onError!(
        asyncError,
        asyncStack,
      );
      await Future<void>.delayed(Duration.zero);

      expect(handled, isTrue);
      expect(reporter.reports, hasLength(2));
      expect(reporter.reports.last.error, same(asyncError));
      expect(reporter.reports.last.stack, same(asyncStack));
      expect(reporter.reports.last.reason, 'platform_dispatcher_error');
      expect(reporter.reports.last.fatal, isTrue);
    });
  });
}
