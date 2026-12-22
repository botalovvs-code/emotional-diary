// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Emotional Diary';

  @override
  String get journalTab => 'Journal';

  @override
  String get reportTab => 'Report';

  @override
  String get addTab => 'Add';

  @override
  String get addEntryTitle => 'New entry';

  @override
  String get addEntryPrompt => 'How are you feeling?';

  @override
  String get emotionHappy => 'Happy';

  @override
  String get emotionSad => 'Sad';

  @override
  String get emotionAngry => 'Angry';

  @override
  String get emotionAnxious => 'Anxious';

  @override
  String get emotionCalm => 'Calm';

  @override
  String get emotionExcited => 'Excited';

  @override
  String get emotionTired => 'Tired';

  @override
  String get emotionNeutral => 'Neutral';

  @override
  String get intensityLabel => 'Intensity';

  @override
  String get noteLabel => 'Note (optional)';

  @override
  String get noteHint => 'What influenced your mood?';

  @override
  String get saveButton => 'Save';

  @override
  String get savingButton => 'Saving…';

  @override
  String get entrySavedMessage => 'Entry added';

  @override
  String get saveEntryError => 'Could not save the entry. Please try again.';

  @override
  String get emptyJournalTitle => 'No entries yet. Add your first emotion!';

  @override
  String get addButton => 'Add entry';

  @override
  String get deleteEntryTooltip => 'Delete entry';

  @override
  String get deleteDialogTitle => 'Delete this entry?';

  @override
  String get deleteDialogMessage => 'The entry will be permanently deleted.';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Delete';

  @override
  String get entryDeletedMessage => 'Entry deleted';

  @override
  String get deleteEntryError =>
      'Could not delete the entry. Please try again.';

  @override
  String get entriesLoadError => 'Could not load entries.';

  @override
  String get reportLoadError => 'Could not load the weekly report.';

  @override
  String get retryButton => 'Retry';

  @override
  String get emptyReportTitle => 'No data for this week';

  @override
  String get weeklyStatsTitle => 'Weekly report (Mon — Sun)';

  @override
  String get summaryTitle => 'Summary';

  @override
  String get chartTitle => 'Entries by emotion';

  @override
  String get chartSemanticsLabel =>
      'Bar chart with the number of entries for each emotion';

  @override
  String get countsTitle => 'Emotion counts';

  @override
  String get totalEntriesLabel => 'Total entries';

  @override
  String get averageIntensityLabel => 'Average intensity';

  @override
  String get dominantEmotionLabel => 'Dominant emotion';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get telemetryTitle => 'Telemetry';

  @override
  String get telemetryDescription =>
      'Analytics and crash reports are configured at build time. Add Firebase configuration to enable them.';

  @override
  String get analyticsStatusLabel => 'Analytics';

  @override
  String get crashlyticsStatusLabel => 'Crashlytics';

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusNotConfigured => 'Not configured';

  @override
  String get testErrorButton => 'Trigger test error';

  @override
  String get testErrorDialogTitle => 'Trigger a test error?';

  @override
  String get testErrorDialogMessage =>
      'A non-fatal error will be sent to Crashlytics. Use this only to verify error reporting.';

  @override
  String get testErrorSentMessage => 'Test error sent to Crashlytics';

  @override
  String get testErrorNotConfiguredMessage =>
      'Crashlytics is not configured; the test error was not sent.';
}
