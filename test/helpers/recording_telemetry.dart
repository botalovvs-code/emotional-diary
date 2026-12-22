import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';

/// Test double that records every analytics call in memory.
class RecordingAnalyticsService implements AnalyticsService {
  RecordingAnalyticsService({this.enabled = true});

  final bool enabled;

  /// Event names in the order they were logged.
  final List<String> events = <String>[];

  /// Parameters of every `mood_added` event.
  final List<({Emotion emotion, int intensity})> moodAdded =
      <({Emotion emotion, int intensity})>[];

  @override
  bool get isEnabled => enabled;

  @override
  Future<void> logAppOpened() async {
    events.add(AnalyticsEvents.appOpened);
  }

  @override
  Future<void> logMoodAdded({
    required Emotion emotion,
    required int intensity,
  }) async {
    events.add(AnalyticsEvents.moodAdded);
    moodAdded.add((emotion: emotion, intensity: intensity));
  }

  @override
  Future<void> logMoodDeleted() async {
    events.add(AnalyticsEvents.moodDeleted);
  }

  @override
  Future<void> logWeeklyReportViewed() async {
    events.add(AnalyticsEvents.weeklyReportViewed);
  }
}

/// One error captured by [RecordingCrashReporter].
class RecordedCrashReport {
  const RecordedCrashReport({
    required this.error,
    required this.stackTrace,
    required this.reason,
    required this.fatal,
  });

  final Object error;
  final StackTrace stackTrace;
  final String? reason;
  final bool fatal;
}

/// Test double that records every crash report in memory.
class RecordingCrashReporter implements CrashReporter {
  RecordingCrashReporter({this.enabled = true});

  final bool enabled;
  final List<RecordedCrashReport> reports = <RecordedCrashReport>[];

  @override
  bool get isEnabled => enabled;

  @override
  Future<void> recordError(
    Object error,
    StackTrace stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    reports.add(
      RecordedCrashReport(
        error: error,
        stackTrace: stackTrace,
        reason: reason,
        fatal: fatal,
      ),
    );
  }
}
