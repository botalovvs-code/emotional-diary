import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAnalytics extends Mock implements FirebaseAnalytics {}

void main() {
  late _MockFirebaseAnalytics firebaseAnalytics;
  late FirebaseAnalyticsService service;

  setUp(() {
    firebaseAnalytics = _MockFirebaseAnalytics();
    when(
      () => firebaseAnalytics.logEvent(
        name: any(named: 'name'),
        parameters: any(named: 'parameters'),
      ),
    ).thenAnswer((_) async {});
    service = FirebaseAnalyticsService(firebaseAnalytics);
  });

  group('FirebaseAnalyticsService', () {
    test('reports itself as enabled', () {
      expect(service.isEnabled, isTrue);
    });

    test('logAppOpened sends app_opened without parameters', () async {
      await service.logAppOpened();

      verify(() => firebaseAnalytics.logEvent(name: 'app_opened')).called(1);
      verifyNoMoreInteractions(firebaseAnalytics);
    });

    test('logWeeklyReportViewed sends weekly_report_viewed', () async {
      await service.logWeeklyReportViewed();

      verify(() => firebaseAnalytics.logEvent(name: 'weekly_report_viewed'))
          .called(1);
      verifyNoMoreInteractions(firebaseAnalytics);
    });

    test('logMoodDeleted sends mood_deleted', () async {
      await service.logMoodDeleted();

      verify(() => firebaseAnalytics.logEvent(name: 'mood_deleted')).called(1);
      verifyNoMoreInteractions(firebaseAnalytics);
    });

    test(
      'logMoodAdded sends mood_added with emotion name and intensity',
      () async {
        await service.logMoodAdded(emotion: Emotion.anxious, intensity: 7);

        verify(
          () => firebaseAnalytics.logEvent(
            name: 'mood_added',
            parameters: <String, Object>{'emotion': 'anxious', 'intensity': 7},
          ),
        ).called(1);
        verifyNoMoreInteractions(firebaseAnalytics);
      },
    );

    test('logMoodAdded serialises every Emotion by its name', () async {
      for (final emotion in Emotion.values) {
        await service.logMoodAdded(emotion: emotion, intensity: 5);

        verify(
          () => firebaseAnalytics.logEvent(
            name: 'mood_added',
            parameters: <String, Object>{
              'emotion': emotion.name,
              'intensity': 5,
            },
          ),
        ).called(1);
      }
    });

    test('propagates Firebase failures to the caller', () async {
      when(
        () => firebaseAnalytics.logEvent(
          name: any(named: 'name'),
          parameters: any(named: 'parameters'),
        ),
      ).thenAnswer(
        (_) => Future<void>.error(StateError('analytics unavailable')),
      );

      await expectLater(service.logAppOpened(), throwsA(isA<StateError>()));
    });
  });

  group('NoOpAnalyticsService', () {
    test('is disabled and completes every call without errors', () async {
      const noOp = NoOpAnalyticsService();

      expect(noOp.isEnabled, isFalse);
      await noOp.logAppOpened();
      await noOp.logMoodAdded(emotion: Emotion.happy, intensity: 8);
      await noOp.logMoodDeleted();
      await noOp.logWeeklyReportViewed();
    });
  });

  group('AnalyticsEvents', () {
    test('uses the event and parameter names required by the product spec', () {
      expect(AnalyticsEvents.appOpened, 'app_opened');
      expect(AnalyticsEvents.moodAdded, 'mood_added');
      expect(AnalyticsEvents.moodDeleted, 'mood_deleted');
      expect(AnalyticsEvents.weeklyReportViewed, 'weekly_report_viewed');
      expect(AnalyticsEvents.paramEmotion, 'emotion');
      expect(AnalyticsEvents.paramIntensity, 'intensity');
    });
  });
}
