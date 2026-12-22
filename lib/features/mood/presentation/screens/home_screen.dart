import 'dart:async';

import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:emotional_diary/features/mood/presentation/screens/add_mood_screen.dart';
import 'package:emotional_diary/features/mood/presentation/screens/journal_screen.dart';
import 'package:emotional_diary/features/mood/presentation/screens/weekly_report_screen.dart';
import 'package:emotional_diary/features/settings/presentation/screens/settings_screen.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Root screen with a Material 3 [NavigationBar] and three destinations:
/// journal, weekly report and add entry.
///
/// An [IndexedStack] keeps the state of all tabs alive, so a half-filled form
/// or the journal scroll position survives tab switches. Saving an entry
/// invalidates the data providers, switches to the journal and shows a
/// confirmation SnackBar.
///
/// Analytics: `app_opened` is logged once when the home screen is created and
/// `weekly_report_viewed` is logged whenever the report tab becomes active
/// (not on every rebuild of the offstage report screen).
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.initialIndex = 0})
    : assert(initialIndex >= 0 && initialIndex <= 2);

  /// Tab shown on first build; defaults to the journal.
  final int initialIndex;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const int _journalIndex = 0;
  static const int _reportIndex = 1;
  static const int _addIndex = 2;

  late int _selectedIndex = widget.initialIndex;

  @override
  void initState() {
    super.initState();
    final analytics = ref.read(analyticsServiceProvider);
    unawaited(analytics.logAppOpened());
    if (_selectedIndex == _reportIndex) {
      unawaited(analytics.logWeeklyReportViewed());
    }
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    if (index == _reportIndex) {
      unawaited(ref.read(analyticsServiceProvider).logWeeklyReportViewed());
    }
    setState(() => _selectedIndex = index);
  }

  void _handleEntrySaved() {
    ref.invalidate(entriesProvider);
    ref.invalidate(weeklyStatsProvider);
    setState(() => _selectedIndex = _journalIndex);

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.entrySavedMessage)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final titles = <String>[
      l10n.journalTab,
      l10n.reportTab,
      l10n.addEntryTitle,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_selectedIndex],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            key: const ValueKey<String>('open-settings-button'),
            tooltip: l10n.settingsTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            JournalScreen(onAddRequested: () => _selectTab(_addIndex)),
            WeeklyReportScreen(onAddRequested: () => _selectTab(_addIndex)),
            AddMoodScreen(onSaved: _handleEntrySaved),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        key: const ValueKey<String>('home-navigation-bar'),
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book_rounded),
            label: l10n.journalTab,
            tooltip: l10n.journalTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: l10n.reportTab,
            tooltip: l10n.reportTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_circle_outline_rounded),
            selectedIcon: const Icon(Icons.add_circle_rounded),
            label: l10n.addTab,
            tooltip: l10n.addTab,
          ),
        ],
      ),
    );
  }
}
