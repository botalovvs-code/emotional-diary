import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Error reporting boundary for fatal and non-fatal failures.
///
/// Defaults to [NoOpCrashReporter]; `main.dart` overrides it with
/// [FirebaseCrashReporter] after Firebase initializes successfully.
abstract interface class CrashReporter {
  /// Whether reports are actually delivered to Crashlytics.
  bool get isEnabled;

  /// Records [error] with its [stackTrace].
  ///
  /// Caught, recoverable failures use `fatal: false`; uncaught asynchronous
  /// errors from [PlatformDispatcher.onError] use `fatal: true`.
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  });
}

/// [CrashReporter] backed by Firebase Crashlytics.
class FirebaseCrashReporter implements CrashReporter {
  FirebaseCrashReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  bool get isEnabled => true;

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) {
    return _crashlytics.recordError(
      error,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }
}

/// Safe fallback used when Firebase / Crashlytics is not configured, on web
/// (Crashlytics has no Flutter web plugin) and in tests.
class NoOpCrashReporter implements CrashReporter {
  const NoOpCrashReporter();

  @override
  bool get isEnabled => false;

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {}
}

/// Application-wide crash reporter.
///
/// Defaults to [NoOpCrashReporter]; tests override it with a recording fake.
final crashReporterProvider = Provider<CrashReporter>((ref) {
  return const NoOpCrashReporter();
});

/// Installs global error hooks that forward failures to [crashReporter].
///
/// * [FlutterError.onError] keeps the previous handler (so debug logs and the
///   red error widget still work) and records framework errors as non-fatal
///   with [CrashReporter.recordError].
/// * [PlatformDispatcher.onError] records uncaught asynchronous errors as
///   fatal and returns `true` so the isolate does not terminate.
///
/// Only called by `FirebaseBootstrap` when Crashlytics is active; on web and
/// without Firebase configuration the default Flutter handlers stay untouched.
void configureGlobalErrorHandlers(CrashReporter crashReporter) {
  final previousOnError = FlutterError.onError;

  FlutterError.onError = (FlutterErrorDetails details) {
    if (previousOnError != null) {
      previousOnError(details);
    } else {
      FlutterError.presentError(details);
    }

    final context = details.context;
    final reason = context == null
        ? 'FlutterError'
        : 'FlutterError: ${context.toDescription()}';

    unawaited(
      crashReporter.recordError(
        details.exception,
        details.stack ?? StackTrace.empty,
        reason: reason,
        fatal: false,
      ),
    );
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
    unawaited(
      crashReporter.recordError(
        error,
        stackTrace,
        reason: 'platform_dispatcher_error',
        fatal: true,
      ),
    );
    return true;
  };
}
