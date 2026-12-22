import 'package:emotional_diary/app/emotional_diary_app.dart';
import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/domain/repositories/mood_repository.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/in_memory_mood_repository.dart';

/// Pumps the real app with an isolated in-memory repository.
///
/// A fresh [UniqueKey] resets the widget tree on every call, which lets one
/// test re-pump the app with another device locale.
Future<void> _pumpDiaryApp(
  WidgetTester tester, {
  required InMemoryMoodRepository repository,
  Locale? locale = const Locale('ru'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [repositoryProvider.overrideWithValue(repository)],
      child: EmotionalDiaryApp(locale: locale),
    ),
  );
  await tester.pumpAndSettle();
}

void _useScreenSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _saveButtonKey = ValueKey<String>('save-entry-button');
const _noteFieldKey = ValueKey<String>('note-field');
const _sliderKey = ValueKey<String>('intensity-slider');

MoodEntry _entry({
  required Emotion emotion,
  required int intensity,
  required DateTime timestamp,
  String note = '',
}) {
  return MoodEntry(
    emotion: emotion,
    intensity: intensity,
    note: note,
    timestamp: timestamp,
  );
}

class _ThrowingMoodRepository implements MoodRepository {
  @override
  Future<MoodEntry> addEntry(MoodEntry entry) {
    return Future<MoodEntry>.error(StateError('addEntry failed'));
  }

  @override
  Future<bool> deleteEntry(int id) {
    return Future<bool>.error(StateError('deleteEntry failed'));
  }

  @override
  Future<List<MoodEntry>> getEntries({DateTime? from, DateTime? to}) {
    return Future<List<MoodEntry>>.error(StateError('getEntries failed'));
  }

  @override
  Future<WeeklyStats> getWeeklyStats({DateTime? referenceDate}) {
    return Future<WeeklyStats>.error(StateError('getWeeklyStats failed'));
  }
}

void main() {
  group('HomeScreen and navigation', () {
    testWidgets('opens on the journal and shows the localized empty state', (
      tester,
    ) async {
      final repository = InMemoryMoodRepository();
      await _pumpDiaryApp(tester, repository: repository);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.text('Журнал'), findsWidgets);
      expect(find.text('Отчёт'), findsOneWidget);
      expect(find.text('Добавить'), findsWidgets);
      expect(find.text('Нет записей. Добавьте первую эмоцию!'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Добавить'), findsOneWidget);
      // The add form is in the IndexedStack but offstage.
      expect(find.text('Как вы себя чувствуете?'), findsNothing);
    });

    testWidgets('empty report state switches to the add tab', (tester) async {
      final repository = InMemoryMoodRepository();
      await _pumpDiaryApp(tester, repository: repository);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Нет данных за эту неделю'), findsOneWidget);
      expect(find.byType(BarChart), findsNothing);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Добавить'));
      await tester.pumpAndSettle();

      expect(find.text('Как вы себя чувствуете?'), findsOneWidget);
      expect(find.text('Новая запись'), findsOneWidget);
    });
  });

  group('Add entry flow', () {
    testWidgets('adds an entry, returns to the journal and shows it', (
      tester,
    ) async {
      final repository = InMemoryMoodRepository();
      await _pumpDiaryApp(tester, repository: repository);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Добавить'));
      await tester.pumpAndSettle();

      expect(find.text('Как вы себя чувствуете?'), findsOneWidget);
      expect(find.text('Новая запись'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);

      // Save is disabled until an emotion is picked.
      expect(
        tester.widget<ElevatedButton>(find.byKey(_saveButtonKey)).onPressed,
        isNull,
      );
      expect(find.text('Сохранить'), findsOneWidget);
      expect(find.text('5 / 10'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey<String>('emotion-happy')));
      await tester.pump();

      expect(
        tester.widget<ElevatedButton>(find.byKey(_saveButtonKey)).onPressed,
        isNotNull,
      );

      // Move the slider to 8 through its callback.
      final slider = tester.widget<Slider>(find.byKey(_sliderKey));
      expect(slider.min, 1);
      expect(slider.max, 10);
      expect(slider.divisions, 9);
      slider.onChanged!(8);
      await tester.pump();
      expect(find.text('8 / 10'), findsOneWidget);

      await tester.ensureVisible(find.byKey(_noteFieldKey));
      await tester.enterText(find.byKey(_noteFieldKey), 'Прогулка в парке');
      await tester.pump();

      await tester.ensureVisible(find.byKey(_saveButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_saveButtonKey));
      await tester.pumpAndSettle();

      // Back on the journal with a confirmation SnackBar and the new entry.
      expect(find.text('Новая запись'), findsNothing);
      expect(find.text('Запись добавлена'), findsOneWidget);
      expect(find.text('Счастливый'), findsOneWidget);
      expect(find.text('8/10'), findsOneWidget);
      expect(find.text('Прогулка в парке'), findsOneWidget);
      expect(find.text('Нет записей. Добавьте первую эмоцию!'), findsNothing);

      final entries = await repository.getEntries();
      expect(entries, hasLength(1));
      expect(entries.single.emotion, Emotion.happy);
      expect(entries.single.intensity, 8);
      expect(entries.single.note, 'Прогулка в парке');

      // The form is reset and the button is disabled again for the next entry.
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Как вы себя чувствуете?'), findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(find.byKey(_saveButtonKey)).onPressed,
        isNull,
      );
      expect(find.text('5 / 10'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byKey(_noteFieldKey)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('enforces the 200-character note limit', (tester) async {
      final repository = InMemoryMoodRepository();
      await _pumpDiaryApp(tester, repository: repository);
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();

      final noteField = tester.widget<TextField>(find.byKey(_noteFieldKey));
      expect(noteField.maxLength, 200);

      await tester.ensureVisible(find.byKey(_noteFieldKey));
      await tester.enterText(find.byKey(_noteFieldKey), 'a' * 250);
      await tester.pump();

      final controller = tester
          .widget<TextField>(find.byKey(_noteFieldKey))
          .controller!;
      expect(controller.text.length, 200);
    });
  });

  group('JournalScreen', () {
    testWidgets(
      'shows entries newest first with date, emotion, intensity and note',
      (tester) async {
        final repository = InMemoryMoodRepository();
        final olderTime = DateTime(2026, 3, 9, 8, 15);
        final newerTime = DateTime(2026, 3, 10, 20, 45);
        await repository.addEntry(
          _entry(
            emotion: Emotion.sad,
            intensity: 3,
            note: 'Старая запись',
            timestamp: olderTime,
          ),
        );
        await repository.addEntry(
          _entry(
            emotion: Emotion.happy,
            intensity: 9,
            note: 'Новая запись',
            timestamp: newerTime,
          ),
        );

        await _pumpDiaryApp(tester, repository: repository);

        expect(find.text('Счастливый'), findsOneWidget);
        expect(find.text('Грустный'), findsOneWidget);
        expect(find.text('9/10'), findsOneWidget);
        expect(find.text('3/10'), findsOneWidget);
        expect(find.text('😊'), findsOneWidget);
        expect(find.text('😢'), findsOneWidget);

        final newerTop = tester.getTopLeft(find.text('Новая запись')).dy;
        final olderTop = tester.getTopLeft(find.text('Старая запись')).dy;
        expect(newerTop, lessThan(olderTop));

        final dateFormat = DateFormat.yMMMd('ru').add_Hm();
        expect(find.text(dateFormat.format(newerTime)), findsOneWidget);
        expect(find.text(dateFormat.format(olderTime)), findsOneWidget);
      },
    );

    testWidgets('deletes an entry only after confirmation', (tester) async {
      final repository = InMemoryMoodRepository();
      final saved = await repository.addEntry(
        _entry(
          emotion: Emotion.sad,
          intensity: 4,
          note: 'Грустный вечер',
          timestamp: DateTime.now(),
        ),
      );
      await _pumpDiaryApp(tester, repository: repository);

      final deleteButton = find.byKey(
        ValueKey<String>('delete-entry-${saved.id}'),
      );
      expect(deleteButton, findsOneWidget);

      // Cancel keeps the entry.
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      expect(find.text('Удалить запись?'), findsOneWidget);
      expect(
        find.text('Запись будет удалена без возможности восстановления.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Отмена'));
      await tester.pumpAndSettle();
      expect(find.text('Удалить запись?'), findsNothing);
      expect(find.text('Грустный вечер'), findsOneWidget);
      expect(await repository.getEntries(), hasLength(1));

      // Confirming removes the entry and brings the empty state back.
      await tester.tap(deleteButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('confirm-delete-button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Запись удалена'), findsOneWidget);
      expect(find.text('Грустный вечер'), findsNothing);
      expect(find.text('Нет записей. Добавьте первую эмоцию!'), findsOneWidget);
      expect(await repository.getEntries(), isEmpty);
    });
  });

  group('WeeklyReportScreen', () {
    testWidgets(
      'shows an 8-bar chart, counters, average and dominant emotion',
      (tester) async {
        final repository = InMemoryMoodRepository();
        final weekStart = WeeklyStats.weekBoundsFor(DateTime.now()).start;
        // 8 + 5 + 6 = 19; 19 / 3 = 6.333... -> displayed as 6.3.
        await repository.addEntry(
          _entry(
            emotion: Emotion.happy,
            intensity: 8,
            timestamp: weekStart.add(const Duration(minutes: 1)),
          ),
        );
        await repository.addEntry(
          _entry(
            emotion: Emotion.happy,
            intensity: 5,
            timestamp: weekStart.add(const Duration(minutes: 2)),
          ),
        );
        await repository.addEntry(
          _entry(
            emotion: Emotion.calm,
            intensity: 6,
            timestamp: weekStart.add(const Duration(minutes: 3)),
          ),
        );

        await _pumpDiaryApp(tester, repository: repository);
        await tester.tap(find.byIcon(Icons.insights_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Отчёт за неделю (ПН — ВС)'), findsOneWidget);
        expect(find.text('Отчёт'), findsWidgets);

        final chartFinder = find.byType(BarChart);
        expect(chartFinder, findsOneWidget);
        final chart = tester.widget<BarChart>(chartFinder);
        final groups = chart.data.barGroups;
        expect(groups, hasLength(Emotion.values.length));
        expect(
          groups.map((group) => group.barRods.single.toY).toList(),
          <double>[2, 0, 0, 0, 1, 0, 0, 0],
        );

        // Counters are listed for emotions with count > 0 only.
        expect(find.text('Счастливый: 2'), findsOneWidget);
        expect(find.text('Спокойный: 1'), findsOneWidget);
        for (final emotion in <Emotion>[
          Emotion.sad,
          Emotion.angry,
          Emotion.anxious,
          Emotion.excited,
          Emotion.tired,
          Emotion.neutral,
        ]) {
          expect(
            find.byKey(ValueKey<String>('emotion-count-${emotion.name}')),
            findsNothing,
            reason: emotion.name,
          );
        }

        expect(find.text('Средняя интенсивность: 6.3'), findsOneWidget);
        expect(
          find.text('Преобладающая эмоция: Счастливый 🎉'),
          findsOneWidget,
        );
        expect(find.text('Всего записей: 3'), findsOneWidget);
      },
    );
  });

  group('Localization', () {
    testWidgets('follows the device locale for EN, RU and UK', (tester) async {
      final repository = InMemoryMoodRepository();
      final dispatcher = tester.binding.platformDispatcher;
      addTearDown(dispatcher.clearLocalesTestValue);

      const expectations =
          <String, ({String empty, String prompt, String save})>{
            'en': (
              empty: 'No entries yet. Add your first emotion!',
              prompt: 'How are you feeling?',
              save: 'Save',
            ),
            'ru': (
              empty: 'Нет записей. Добавьте первую эмоцию!',
              prompt: 'Как вы себя чувствуете?',
              save: 'Сохранить',
            ),
            'uk': (
              empty: 'Записів ще немає. Додайте першу емоцію!',
              prompt: 'Як ви почуваєтеся?',
              save: 'Зберегти',
            ),
          };
      const tabs = <String, List<String>>{
        'en': <String>['Journal', 'Report', 'Add'],
        'ru': <String>['Журнал', 'Отчёт', 'Добавить'],
        'uk': <String>['Щоденник', 'Звіт', 'Додати'],
      };

      for (final localeCode in expectations.keys) {
        dispatcher.localesTestValue = <Locale>[Locale(localeCode)];
        // locale: null means "use the system language".
        await _pumpDiaryApp(tester, repository: repository, locale: null);
        final expected = expectations[localeCode]!;

        for (final tabLabel in tabs[localeCode]!) {
          expect(
            find.text(tabLabel),
            findsWidgets,
            reason: '$localeCode tab $tabLabel',
          );
        }
        expect(find.text(expected.empty), findsOneWidget, reason: localeCode);

        await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
        await tester.pumpAndSettle();
        expect(find.text(expected.prompt), findsOneWidget, reason: localeCode);
        expect(find.text(expected.save), findsOneWidget, reason: localeCode);
      }

      // An unsupported device language falls back to English.
      dispatcher.localesTestValue = const <Locale>[Locale('de')];
      await _pumpDiaryApp(tester, repository: repository, locale: null);
      expect(
        find.text('No entries yet. Add your first emotion!'),
        findsOneWidget,
      );
    });
  });

  group('Error handling', () {
    testWidgets('shows localized placeholders when providers fail', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          retry: (int retryCount, Object error) => null,
          overrides: [
            repositoryProvider.overrideWithValue(_ThrowingMoodRepository()),
          ],
          child: const EmotionalDiaryApp(locale: Locale('ru')),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Не удалось загрузить записи.'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Повторить'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(
        find.text('Не удалось загрузить отчёт за неделю.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(ElevatedButton, 'Повторить'), findsOneWidget);

      // A failed save keeps the user on the form and shows an error SnackBar.
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('emotion-calm')));
      await tester.pump();
      await tester.ensureVisible(find.byKey(_saveButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_saveButtonKey));
      await tester.pumpAndSettle();

      expect(
        find.text('Не удалось сохранить запись. Попробуйте ещё раз.'),
        findsOneWidget,
      );
      expect(find.text('Как вы себя чувствуете?'), findsOneWidget);
    });
  });

  group('Adaptive layout', () {
    testWidgets('renders all tabs at 320dp and 600dp widths without overflow', (
      tester,
    ) async {
      _useScreenSize(tester, const Size(320, 640));
      final repository = InMemoryMoodRepository();
      await repository.addEntry(
        _entry(
          emotion: Emotion.excited,
          intensity: 10,
          note:
              'Очень длинная заметка на русском языке, чтобы проверить '
              'перенос строк на узком экране шириной 320 пикселей.',
          timestamp: DateTime.now(),
        ),
      );
      await repository.addEntry(
        _entry(
          emotion: Emotion.anxious,
          intensity: 4,
          timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      );

      await _pumpDiaryApp(tester, repository: repository);
      expect(find.text('Воодушевлённый'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(BarChart), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Как вы себя чувствуете?'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Widen the surface to the upper bound of the supported range.
      tester.view.physicalSize = const Size(600, 900);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(BarChart), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
