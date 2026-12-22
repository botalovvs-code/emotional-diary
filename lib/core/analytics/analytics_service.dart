import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Names and parameter keys of the analytics events tracked by the app.
abstract final class AnalyticsEvents {
  static const String appOpened = 'app_opened';
  static const String moodAdded = 'mood_added';
  static const String moodDeleted = 'mood_deleted';
  static const String weeklyReportViewed = 'weekly_report_viewed';

  static const String paramEmotion = 'emotion';
  static const String paramIntensity = 'intensity';
}

/// Telemetry boundary for product analytics.
///
/// Screens depend on this abstraction rather than on `FirebaseAnalytics`
/// directly, so the app can run without Firebase configuration and unit /
/// widget tests can substitute a recording fake.
abstract interface class AnalyticsService {
  /// Whether events are actually delivered to a backend.
  bool get isEnabled;

  /// A new app session reached the home screen.
  Future<void> logAppOpened();

  /// The user saved a new mood entry.
  Future<void> logMoodAdded({required Emotion emotion, required int intensity});

  /// The user deleted a mood entry.
  Future<void> logMoodDeleted();

  /// The user opened the weekly report tab.
  Future<void> logWeeklyReportViewed();
}

/// [AnalyticsService] backed by Firebase Analytics.
class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalyticsService(this._analytics);

  final FirebaseAnalytics _analytics;

  @override
  bool get isEnabled => true;

  @override
  Future<void> logAppOpened() {
    return _analytics.logEvent(name: AnalyticsEvents.appOpened);
  }

  @override
  Future<void> logMoodAdded({
    required Emotion emotion,
    required int intensity,
  }) {
    return _analytics.logEvent(
      name: AnalyticsEvents.moodAdded,
      parameters: <String, Object>{
        AnalyticsEvents.paramEmotion: emotion.name,
        AnalyticsEvents.paramIntensity: intensity,
      },
    );
  }

  @override
  Future<void> logMoodDeleted() {
    return _analytics.logEvent(name: AnalyticsEvents.moodDeleted);
  }

  @override
  Future<void> logWeeklyReportViewed() {
    return _analytics.logEvent(name: AnalyticsEvents.weeklyReportViewed);
  }
}

/// Safe fallback used when Firebase is not configured and in tests.
class NoOpAnalyticsService implements AnalyticsService {
  const NoOpAnalyticsService();

  @override
  bool get isEnabled => false;

  @override
  Future<void> logAppOpened() async {}

  @override
  Future<void> logMoodAdded({
    required Emotion emotion,
    required int intensity,
  }) async {}

  @override
  Future<void> logMoodDeleted() async {}

  @override
  Future<void> logWeeklyReportViewed() async {}
}

/// Application-wide analytics service.
///
/// Defaults to [NoOpAnalyticsService]; `main.dart` overrides it with a
/// Firebase-backed service when configuration is present. Tests override it
/// with a recording fake.
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return const NoOpAnalyticsService();
});
