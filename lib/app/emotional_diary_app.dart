import 'package:emotional_diary/app/theme.dart';
import 'package:emotional_diary/features/mood/presentation/screens/home_screen.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget of the Emotional Diary app.
///
/// The language follows the device locale when [locale] is `null` (the normal
/// production case). Tests and previews can pass an explicit [locale] to force
/// one of the supported languages.
class EmotionalDiaryApp extends StatelessWidget {
  const EmotionalDiaryApp({super.key, this.locale});

  /// Optional locale override; `null` means "use the system language".
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    );
  }
}
