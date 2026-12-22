// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Емоційний щоденник';

  @override
  String get journalTab => 'Щоденник';

  @override
  String get reportTab => 'Звіт';

  @override
  String get addTab => 'Додати';

  @override
  String get addEntryTitle => 'Новий запис';

  @override
  String get addEntryPrompt => 'Як ви почуваєтеся?';

  @override
  String get emotionHappy => 'Щасливий';

  @override
  String get emotionSad => 'Сумний';

  @override
  String get emotionAngry => 'Злий';

  @override
  String get emotionAnxious => 'Тривожний';

  @override
  String get emotionCalm => 'Спокійний';

  @override
  String get emotionExcited => 'Піднесений';

  @override
  String get emotionTired => 'Втомлений';

  @override
  String get emotionNeutral => 'Нейтральний';

  @override
  String get intensityLabel => 'Інтенсивність';

  @override
  String get noteLabel => 'Нотатка (необов’язково)';

  @override
  String get noteHint => 'Що вплинуло на ваш настрій?';

  @override
  String get saveButton => 'Зберегти';

  @override
  String get savingButton => 'Збереження…';

  @override
  String get entrySavedMessage => 'Запис додано';

  @override
  String get saveEntryError => 'Не вдалося зберегти запис. Спробуйте ще раз.';

  @override
  String get emptyJournalTitle => 'Записів ще немає. Додайте першу емоцію!';

  @override
  String get addButton => 'Додати';

  @override
  String get deleteEntryTooltip => 'Видалити запис';

  @override
  String get deleteDialogTitle => 'Видалити цей запис?';

  @override
  String get deleteDialogMessage => 'Запис буде остаточно видалено.';

  @override
  String get cancelButton => 'Скасувати';

  @override
  String get deleteButton => 'Видалити';

  @override
  String get entryDeletedMessage => 'Запис видалено';

  @override
  String get deleteEntryError => 'Не вдалося видалити запис. Спробуйте ще раз.';

  @override
  String get entriesLoadError => 'Не вдалося завантажити записи.';

  @override
  String get reportLoadError => 'Не вдалося завантажити звіт за тиждень.';

  @override
  String get retryButton => 'Повторити';

  @override
  String get emptyReportTitle => 'Немає даних за цей тиждень';

  @override
  String get weeklyStatsTitle => 'Звіт за тиждень (ПН — НД)';

  @override
  String get summaryTitle => 'Підсумок';

  @override
  String get chartTitle => 'Записи за емоціями';

  @override
  String get chartSemanticsLabel =>
      'Стовпчаста діаграма кількості записів за емоціями';

  @override
  String get countsTitle => 'Лічильники емоцій';

  @override
  String get totalEntriesLabel => 'Усього записів';

  @override
  String get averageIntensityLabel => 'Середня інтенсивність';

  @override
  String get dominantEmotionLabel => 'Домінантна емоція';

  @override
  String get settingsTooltip => 'Налаштування';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get telemetryTitle => 'Телеметрія';

  @override
  String get telemetryDescription =>
      'Аналітика та звіти про помилки налаштовуються під час збирання. Додайте конфігурацію Firebase, щоб увімкнути їх.';

  @override
  String get analyticsStatusLabel => 'Аналітика';

  @override
  String get crashlyticsStatusLabel => 'Crashlytics';

  @override
  String get statusConnected => 'Підключено';

  @override
  String get statusNotConfigured => 'Не налаштовано';

  @override
  String get testErrorButton => 'Викликати помилку';

  @override
  String get testErrorDialogTitle => 'Викликати тестову помилку?';

  @override
  String get testErrorDialogMessage =>
      'До Crashlytics буде надіслано нефатальну помилку. Використовуйте це лише для перевірки моніторингу.';

  @override
  String get testErrorSentMessage => 'Тестову помилку надіслано до Crashlytics';

  @override
  String get testErrorNotConfiguredMessage =>
      'Crashlytics не налаштовано: тестову помилку не надіслано.';
}
