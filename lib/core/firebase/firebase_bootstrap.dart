import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/firebase_options.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Result of telemetry bootstrap: the services to inject into Riverpod and
/// whether Firebase was actually initialized.
@immutable
class TelemetryServices {
  const TelemetryServices({
    required this.analytics,
    required this.crashReporter,
    required this.firebaseInitialized,
    this.disabledReason,
  });

  /// Fallback used when Firebase is not configured or failed to initialize.
  factory TelemetryServices.disabled(String reason) {
    return TelemetryServices(
      analytics: const NoOpAnalyticsService(),
      crashReporter: const NoOpCrashReporter(),
      firebaseInitialized: false,
      disabledReason: reason,
    );
  }

  final AnalyticsService analytics;
  final CrashReporter crashReporter;
  final bool firebaseInitialized;
  final String? disabledReason;
}

/// Initializes Firebase Analytics and Crashlytics with graceful degradation.
///
/// Firebase is optional: the app must start without configuration (local
/// development, tests, public CI). Initialization is attempted only when:
///
/// * it is not disabled with `--dart-define=FIREBASE_ENABLED=false`;
/// * the platform is supported (Android, iOS or web);
/// * on web, all required `FIREBASE_WEB_*` dart-defines are non-empty.
///
/// On Android/iOS the native config files (`google-services.json` /
/// `GoogleService-Info.plist`) are read by `Firebase.initializeApp()`; if they
/// are missing, initialization throws and is caught, leaving no-op telemetry.
/// Crashlytics is skipped on web because FlutterFire has no web implementation
/// for it; Analytics works on all three platforms.
abstract final class FirebaseBootstrap {
  static const bool _enabled = bool.fromEnvironment(
    'FIREBASE_ENABLED',
    defaultValue: true,
  );

  /// Whether an initialization attempt should be made for the given platform
  /// and [options]. Exposed for unit tests and documentation.
  static bool shouldAttemptInitialization({
    required bool isWeb,
    required bool isNativeMobile,
    required bool enabled,
    required FirebaseOptions options,
  }) {
    if (!enabled) {
      return false;
    }
    if (isWeb) {
      return hasUsableOptions(options, requireMeasurementId: true);
    }
    // Native config files cannot be inspected from Dart; attempt
    // initialization and catch a missing/invalid configuration.
    return isNativeMobile;
  }

  /// True when [options] contains the identifiers required to initialize the
  /// Firebase app (and, optionally, the Analytics measurement id used on web).
  static bool hasUsableOptions(
    FirebaseOptions options, {
    required bool requireMeasurementId,
  }) {
    final hasCoreFields =
        options.apiKey.isNotEmpty &&
        options.appId.isNotEmpty &&
        options.messagingSenderId.isNotEmpty &&
        options.projectId.isNotEmpty;
    if (!hasCoreFields) {
      return false;
    }
    if (requireMeasurementId) {
      return options.measurementId != null && options.measurementId!.isNotEmpty;
    }
    return true;
  }

  /// Initializes Firebase if configuration is available and returns the
  /// analytics / crash reporting services to inject into `ProviderScope`.
  ///
  /// Never throws: any configuration or plugin error disables telemetry and
  /// lets the application continue with no-op services.
  static Future<TelemetryServices> initialize() async {
    final options = DefaultFirebaseOptions.currentPlatform;
    final isWeb = kIsWeb;
    final isNativeMobile =
        !isWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);

    if (!shouldAttemptInitialization(
      isWeb: isWeb,
      isNativeMobile: isNativeMobile,
      enabled: _enabled,
      options: options,
    )) {
      return TelemetryServices.disabled(
        !_enabled
            ? 'Firebase is disabled with FIREBASE_ENABLED=false'
            : isWeb
            ? 'Firebase web options are not configured'
            : 'Firebase is not supported on this platform',
      );
    }

    final hasDartOptions = hasUsableOptions(
      options,
      requireMeasurementId: false,
    );

    try {
      final app = await Firebase.initializeApp(
        // Native builds without generated options rely on their config files.
        options: hasDartOptions ? options : null,
      );
      debugPrint('Firebase initialized for app "${app.name}"');
    } on Object catch (error) {
      debugPrint('Firebase is not configured; telemetry disabled: $error');
      return TelemetryServices.disabled(
        'Firebase.initializeApp failed: $error',
      );
    }

    final analytics = await _createAnalytics();
    // FlutterFire Crashlytics has no web plugin; skip it on web.
    final crashReporter = isWeb
        ? const NoOpCrashReporter()
        : await _createCrashReporter();

    if (crashReporter.isEnabled) {
      configureGlobalErrorHandlers(crashReporter);
    }

    return TelemetryServices(
      analytics: analytics,
      crashReporter: crashReporter,
      firebaseInitialized: true,
    );
  }

  static Future<AnalyticsService> _createAnalytics() async {
    try {
      final analytics = FirebaseAnalytics.instance;
      final service = FirebaseAnalyticsService(analytics);
      try {
        await analytics.setAnalyticsCollectionEnabled(true);
      } on Object catch (error) {
        debugPrint('Could not enable Analytics collection: $error');
      }
      return service;
    } on Object catch (error) {
      debugPrint('Firebase Analytics is unavailable: $error');
      return const NoOpAnalyticsService();
    }
  }

  static Future<CrashReporter> _createCrashReporter() async {
    try {
      final crashlytics = FirebaseCrashlytics.instance;
      final reporter = FirebaseCrashReporter(crashlytics);
      try {
        await crashlytics.setCrashlyticsCollectionEnabled(true);
      } on Object catch (error) {
        debugPrint('Could not enable Crashlytics collection: $error');
      }
      return reporter;
    } on Object catch (error) {
      debugPrint('Firebase Crashlytics is unavailable: $error');
      return const NoOpCrashReporter();
    }
  }
}
