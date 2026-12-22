// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Эмоциональный дневник';

  @override
  String get journalTab => 'Журнал';

  @override
  String get reportTab => 'Отчёт';

  @override
  String get addTab => 'Добавить';

  @override
  String get addEntryTitle => 'Новая запись';

  @override
  String get addEntryPrompt => 'Как вы себя чувствуете?';

  @override
  String get emotionHappy => 'Счастливый';

  @override
  String get emotionSad => 'Грустный';

  @override
  String get emotionAngry => 'Злой';

  @override
  String get emotionAnxious => 'Тревожный';

  @override
  String get emotionCalm => 'Спокойный';

  @override
  String get emotionExcited => 'Воодушевлённый';

  @override
  String get emotionTired => 'Уставший';

  @override
  String get emotionNeutral => 'Нейтральный';

  @override
  String get intensityLabel => 'Интенсивность';

  @override
  String get noteLabel => 'Заметка (необязательно)';

  @override
  String get noteHint => 'Что повлияло на ваше настроение?';

  @override
  String get saveButton => 'Сохранить';

  @override
  String get savingButton => 'Сохранение…';

  @override
  String get entrySavedMessage => 'Запись добавлена';

  @override
  String get saveEntryError =>
      'Не удалось сохранить запись. Попробуйте ещё раз.';

  @override
  String get emptyJournalTitle => 'Нет записей. Добавьте первую эмоцию!';

  @override
  String get addButton => 'Добавить';

  @override
  String get deleteEntryTooltip => 'Удалить запись';

  @override
  String get deleteDialogTitle => 'Удалить запись?';

  @override
  String get deleteDialogMessage =>
      'Запись будет удалена без возможности восстановления.';

  @override
  String get cancelButton => 'Отмена';

  @override
  String get deleteButton => 'Удалить';

  @override
  String get entryDeletedMessage => 'Запись удалена';

  @override
  String get deleteEntryError =>
      'Не удалось удалить запись. Попробуйте ещё раз.';

  @override
  String get entriesLoadError => 'Не удалось загрузить записи.';

  @override
  String get reportLoadError => 'Не удалось загрузить отчёт за неделю.';

  @override
  String get retryButton => 'Повторить';

  @override
  String get emptyReportTitle => 'Нет данных за эту неделю';

  @override
  String get weeklyStatsTitle => 'Отчёт за неделю (ПН — ВС)';

  @override
  String get summaryTitle => 'Сводка';

  @override
  String get chartTitle => 'Записи по эмоциям';

  @override
  String get chartSemanticsLabel =>
      'Столбчатая диаграмма количества записей по эмоциям';

  @override
  String get countsTitle => 'Счётчики эмоций';

  @override
  String get totalEntriesLabel => 'Всего записей';

  @override
  String get averageIntensityLabel => 'Средняя интенсивность';

  @override
  String get dominantEmotionLabel => 'Преобладающая эмоция';

  @override
  String get settingsTooltip => 'Настройки';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get telemetryTitle => 'Телеметрия';

  @override
  String get telemetryDescription =>
      'Аналитика и отчёты об ошибках настраиваются при сборке. Добавьте конфигурацию Firebase, чтобы включить их.';

  @override
  String get analyticsStatusLabel => 'Аналитика';

  @override
  String get crashlyticsStatusLabel => 'Crashlytics';

  @override
  String get statusConnected => 'Подключено';

  @override
  String get statusNotConfigured => 'Не настроено';

  @override
  String get testErrorButton => 'Вызвать ошибку';

  @override
  String get testErrorDialogTitle => 'Вызвать тестовую ошибку?';

  @override
  String get testErrorDialogMessage =>
      'В Crashlytics будет отправлена нефатальная ошибка. Используйте это только для проверки мониторинга.';

  @override
  String get testErrorSentMessage => 'Тестовая ошибка отправлена в Crashlytics';

  @override
  String get testErrorNotConfiguredMessage =>
      'Crashlytics не настроен: тестовая ошибка не отправлена.';
}
