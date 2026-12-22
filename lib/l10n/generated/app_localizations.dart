import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('uk'),
  ];

  /// Application name shown in the title bar and task switcher.
  ///
  /// In en, this message translates to:
  /// **'Emotional Diary'**
  String get appTitle;

  /// Label of the journal tab in the bottom navigation bar.
  ///
  /// In en, this message translates to:
  /// **'Journal'**
  String get journalTab;

  /// Label of the weekly report tab in the bottom navigation bar.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTab;

  /// Label of the add-entry tab in the bottom navigation bar.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addTab;

  /// No description provided for @addEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get addEntryTitle;

  /// No description provided for @addEntryPrompt.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get addEntryPrompt;

  /// No description provided for @emotionHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get emotionHappy;

  /// No description provided for @emotionSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get emotionSad;

  /// No description provided for @emotionAngry.
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get emotionAngry;

  /// No description provided for @emotionAnxious.
  ///
  /// In en, this message translates to:
  /// **'Anxious'**
  String get emotionAnxious;

  /// No description provided for @emotionCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get emotionCalm;

  /// No description provided for @emotionExcited.
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get emotionExcited;

  /// No description provided for @emotionTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get emotionTired;

  /// No description provided for @emotionNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get emotionNeutral;

  /// No description provided for @intensityLabel.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get intensityLabel;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteLabel;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'What influenced your mood?'**
  String get noteHint;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @savingButton.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingButton;

  /// No description provided for @entrySavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Entry added'**
  String get entrySavedMessage;

  /// No description provided for @saveEntryError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the entry. Please try again.'**
  String get saveEntryError;

  /// No description provided for @emptyJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'No entries yet. Add your first emotion!'**
  String get emptyJournalTitle;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addButton;

  /// No description provided for @deleteEntryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get deleteEntryTooltip;

  /// No description provided for @deleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteDialogTitle;

  /// No description provided for @deleteDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'The entry will be permanently deleted.'**
  String get deleteDialogMessage;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @entryDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get entryDeletedMessage;

  /// No description provided for @deleteEntryError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the entry. Please try again.'**
  String get deleteEntryError;

  /// No description provided for @entriesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load entries.'**
  String get entriesLoadError;

  /// No description provided for @reportLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the weekly report.'**
  String get reportLoadError;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @emptyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'No data for this week'**
  String get emptyReportTitle;

  /// Heading of the weekly report screen.
  ///
  /// In en, this message translates to:
  /// **'Weekly report (Mon — Sun)'**
  String get weeklyStatsTitle;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @chartTitle.
  ///
  /// In en, this message translates to:
  /// **'Entries by emotion'**
  String get chartTitle;

  /// No description provided for @chartSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Bar chart with the number of entries for each emotion'**
  String get chartSemanticsLabel;

  /// No description provided for @countsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emotion counts'**
  String get countsTitle;

  /// No description provided for @totalEntriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Total entries'**
  String get totalEntriesLabel;

  /// No description provided for @averageIntensityLabel.
  ///
  /// In en, this message translates to:
  /// **'Average intensity'**
  String get averageIntensityLabel;

  /// No description provided for @dominantEmotionLabel.
  ///
  /// In en, this message translates to:
  /// **'Dominant emotion'**
  String get dominantEmotionLabel;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @telemetryTitle.
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get telemetryTitle;

  /// No description provided for @telemetryDescription.
  ///
  /// In en, this message translates to:
  /// **'Analytics and crash reports are configured at build time. Add Firebase configuration to enable them.'**
  String get telemetryDescription;

  /// No description provided for @analyticsStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsStatusLabel;

  /// No description provided for @crashlyticsStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Crashlytics'**
  String get crashlyticsStatusLabel;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @statusNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get statusNotConfigured;

  /// No description provided for @testErrorButton.
  ///
  /// In en, this message translates to:
  /// **'Trigger test error'**
  String get testErrorButton;

  /// No description provided for @testErrorDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Trigger a test error?'**
  String get testErrorDialogTitle;

  /// No description provided for @testErrorDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'A non-fatal error will be sent to Crashlytics. Use this only to verify error reporting.'**
  String get testErrorDialogMessage;

  /// No description provided for @testErrorSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Test error sent to Crashlytics'**
  String get testErrorSentMessage;

  /// No description provided for @testErrorNotConfiguredMessage.
  ///
  /// In en, this message translates to:
  /// **'Crashlytics is not configured; the test error was not sent.'**
  String get testErrorNotConfiguredMessage;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
