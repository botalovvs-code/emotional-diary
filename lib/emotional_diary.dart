/// Public API of the Emotional Diary app (stages 1 and 2).
///
/// Import this library to access the domain model, drift database and
/// repository, Riverpod providers, localization helpers, theme and screens.
library;

export 'app/emotional_diary_app.dart';
export 'app/theme.dart';
export 'core/analytics/analytics_service.dart';
export 'core/crash_reporting/crash_reporter.dart';
export 'core/database/app_database.dart';
export 'core/firebase/firebase_bootstrap.dart';
export 'features/mood/data/repositories/drift_mood_repository.dart';
export 'features/mood/domain/entities/emotion.dart';
export 'features/mood/domain/entities/mood_entry.dart';
export 'features/mood/domain/entities/weekly_stats.dart';
export 'features/mood/domain/repositories/mood_repository.dart';
export 'features/mood/presentation/l10n/emotion_localization.dart';
export 'features/mood/presentation/providers/mood_providers.dart';
export 'features/mood/presentation/screens/add_mood_screen.dart';
export 'features/mood/presentation/screens/home_screen.dart';
export 'features/mood/presentation/screens/journal_screen.dart';
export 'features/mood/presentation/screens/weekly_report_screen.dart';
export 'features/mood/presentation/theme/emotion_visuals.dart';
export 'features/mood/presentation/utils/date_time_formatting.dart';
export 'features/mood/presentation/widgets/emotion_avatar.dart';
export 'features/mood/presentation/widgets/empty_state.dart';
export 'features/mood/presentation/widgets/error_view.dart';
export 'features/mood/presentation/widgets/mood_entry_card.dart';
export 'features/mood/presentation/widgets/weekly_bar_chart.dart';
export 'features/settings/presentation/screens/settings_screen.dart';
export 'l10n/generated/app_localizations.dart';
