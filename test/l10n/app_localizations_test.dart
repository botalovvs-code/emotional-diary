import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/presentation/l10n/emotion_localization.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const expectedLabels = <String, Map<Emotion, String>>{
    'en': <Emotion, String>{
      Emotion.happy: 'Happy',
      Emotion.sad: 'Sad',
      Emotion.angry: 'Angry',
      Emotion.anxious: 'Anxious',
      Emotion.calm: 'Calm',
      Emotion.excited: 'Excited',
      Emotion.tired: 'Tired',
      Emotion.neutral: 'Neutral',
    },
    'ru': <Emotion, String>{
      Emotion.happy: 'Счастливый',
      Emotion.sad: 'Грустный',
      Emotion.angry: 'Злой',
      Emotion.anxious: 'Тревожный',
      Emotion.calm: 'Спокойный',
      Emotion.excited: 'Воодушевлённый',
      Emotion.tired: 'Уставший',
      Emotion.neutral: 'Нейтральный',
    },
    'uk': <Emotion, String>{
      Emotion.happy: 'Щасливий',
      Emotion.sad: 'Сумний',
      Emotion.angry: 'Злий',
      Emotion.anxious: 'Тривожний',
      Emotion.calm: 'Спокійний',
      Emotion.excited: 'Піднесений',
      Emotion.tired: 'Втомлений',
      Emotion.neutral: 'Нейтральний',
    },
  };

  group('AppLocalizations', () {
    test('supports English, Russian and Ukrainian', () {
      expect(AppLocalizations.supportedLocales, const <Locale>[
        Locale('en'),
        Locale('ru'),
        Locale('uk'),
      ]);
    });

    test('translates the application title', () async {
      const expectedTitles = <String, String>{
        'en': 'Emotional Diary',
        'ru': 'Эмоциональный дневник',
        'uk': 'Емоційний щоденник',
      };

      for (final entry in expectedTitles.entries) {
        final l10n = await AppLocalizations.delegate.load(Locale(entry.key));
        expect(l10n.appTitle, entry.value);
      }
    });

    test('localizes all eight emotions in every locale', () async {
      for (final localeCode in expectedLabels.keys) {
        final l10n = await AppLocalizations.delegate.load(Locale(localeCode));
        for (final emotion in Emotion.values) {
          expect(
            emotion.label(l10n),
            expectedLabels[localeCode]![emotion],
            reason: '$localeCode/${emotion.name}',
          );
        }
      }
    });

    test('all emotion labels are unique within a locale', () async {
      for (final localeCode in expectedLabels.keys) {
        final l10n = await AppLocalizations.delegate.load(Locale(localeCode));
        final labels = Emotion.values
            .map((emotion) => emotion.label(l10n))
            .toSet();
        expect(labels, hasLength(Emotion.values.length), reason: localeCode);
      }
    });
  });
}
