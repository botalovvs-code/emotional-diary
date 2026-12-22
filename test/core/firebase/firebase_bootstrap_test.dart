import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/core/firebase/firebase_bootstrap.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

FirebaseOptions _options({
  String apiKey = 'test-api-key',
  String appId = '1:123:web:abc',
  String messagingSenderId = '123',
  String projectId = 'emotional-diary-test',
  String? measurementId = 'G-TEST123',
}) {
  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    measurementId: measurementId,
  );
}

void main() {
  group('FirebaseBootstrap.shouldAttemptInitialization', () {
    test('is false when Firebase is disabled explicitly', () {
      expect(
        FirebaseBootstrap.shouldAttemptInitialization(
          isWeb: true,
          isNativeMobile: false,
          enabled: false,
          options: _options(),
        ),
        isFalse,
      );
      expect(
        FirebaseBootstrap.shouldAttemptInitialization(
          isWeb: false,
          isNativeMobile: true,
          enabled: false,
          options: _options(),
        ),
        isFalse,
      );
    });

    test('on web requires complete options including measurementId', () {
      expect(
        FirebaseBootstrap.shouldAttemptInitialization(
          isWeb: true,
          isNativeMobile: false,
          enabled: true,
          options: _options(),
        ),
        isTrue,
      );
      expect(
        FirebaseBootstrap.shouldAttemptInitialization(
          isWeb: true,
          isNativeMobile: false,
          enabled: true,
          options: _options(measurementId: null),
        ),
        isFalse,
      );
      expect(
        FirebaseBootstrap.shouldAttemptInitialization(
          isWeb: true,
          isNativeMobile: false,
          enabled: true,
          options: _options(apiKey: ''),
        ),
        isFalse,
      );
    });

    test('on native mobile attempts initialization even with template options', () {
      // Native builds read google-services.json / GoogleService-Info.plist;
      // a missing configuration is caught inside FirebaseBootstrap.initialize.
      expect(
        FirebaseBootstrap.shouldAttemptInitialization(
          isWeb: false,
          isNativeMobile: true,
          enabled: true,
          options: const FirebaseOptions(
            apiKey: '',
            appId: '',
            messagingSenderId: '',
            projectId: '',
          ),
        ),
        isTrue,
      );
    });

    test('skips unsupported platforms', () {
      expect(
        FirebaseBootstrap.shouldAttemptInitialization(
          isWeb: false,
          isNativeMobile: false,
          enabled: true,
          options: _options(),
        ),
        isFalse,
      );
    });
  });

  group('FirebaseBootstrap.hasUsableOptions', () {
    test('requires apiKey, appId, messagingSenderId and projectId', () {
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(),
          requireMeasurementId: false,
        ),
        isTrue,
      );
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(apiKey: ''),
          requireMeasurementId: false,
        ),
        isFalse,
      );
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(appId: ''),
          requireMeasurementId: false,
        ),
        isFalse,
      );
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(messagingSenderId: ''),
          requireMeasurementId: false,
        ),
        isFalse,
      );
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(projectId: ''),
          requireMeasurementId: false,
        ),
        isFalse,
      );
    });

    test('optionally requires a measurement id for web analytics', () {
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(measurementId: null),
          requireMeasurementId: true,
        ),
        isFalse,
      );
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(measurementId: ''),
          requireMeasurementId: true,
        ),
        isFalse,
      );
      expect(
        FirebaseBootstrap.hasUsableOptions(
          _options(measurementId: 'G-TEST123'),
          requireMeasurementId: true,
        ),
        isTrue,
      );
    });
  });

  group('TelemetryServices.disabled', () {
    test('returns no-op services with a disabled reason', () {
      final services = TelemetryServices.disabled('not configured');

      expect(services.firebaseInitialized, isFalse);
      expect(services.disabledReason, 'not configured');
      expect(services.analytics, isA<NoOpAnalyticsService>());
      expect(services.crashReporter, isA<NoOpCrashReporter>());
      expect(services.analytics.isEnabled, isFalse);
      expect(services.crashReporter.isEnabled, isFalse);
    });
  });
}
