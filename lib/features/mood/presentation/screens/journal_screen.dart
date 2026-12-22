import 'dart:async';

import 'package:emotional_diary/core/analytics/analytics_service.dart';
import 'package:emotional_diary/core/crash_reporting/crash_reporter.dart';
import 'package:emotional_diary/features/mood/domain/entities/mood_entry.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/empty_state.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/error_view.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/mood_entry_card.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Journal tab: a newest-first list of mood entries with pull-to-refresh and
/// delete-with-confirmation.
class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key, this.onAddRequested});

  /// Called from the empty state to switch to the add-entry tab.
  final VoidCallback? onAddRequested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entriesAsync = ref.watch(entriesProvider);

    return entriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        return ErrorView(
          key: const ValueKey<String>('journal-error'),
          message: l10n.entriesLoadError,
          retryLabel: l10n.retryButton,
          onRetry: () => ref.invalidate(entriesProvider),
        );
      },
      data: (entries) => _buildContent(context, ref, l10n, entries),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<MoodEntry> entries,
  ) {
    if (entries.isEmpty) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return RefreshIndicator(
                onRefresh: () => _refresh(ref),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: EmptyState(
                      key: const ValueKey<String>('journal-empty-state'),
                      icon: Icons.menu_book_rounded,
                      title: l10n.emptyJournalTitle,
                      actionLabel: l10n.addButton,
                      onAction: onAddRequested,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView.separated(
            key: const PageStorageKey<String>('journal-list'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            itemCount: entries.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return MoodEntryCard(
                key: ValueKey<String>('mood-entry-${entry.id}'),
                entry: entry,
                onDelete: () => _confirmDelete(context, ref, entry),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(entriesProvider);
    try {
      await ref.read(entriesProvider.future);
    } on Object {
      // The failure is exposed by entriesProvider and rendered as ErrorView.
      // Rethrowing here would surface as an unhandled RefreshIndicator error.
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    MoodEntry entry,
  ) async {
    final entryId = entry.id;
    if (entryId == null) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: Text(dialogL10n.deleteDialogTitle),
          content: Text(dialogL10n.deleteDialogMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogL10n.cancelButton),
            ),
            FilledButton(
              key: const ValueKey<String>('confirm-delete-button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogL10n.deleteButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(repositoryProvider);
    final analytics = ref.read(analyticsServiceProvider);
    final crashReporter = ref.read(crashReporterProvider);

    try {
      final deleted = await repository.deleteEntry(entryId);
      ref.invalidate(entriesProvider);
      ref.invalidate(weeklyStatsProvider);
      if (deleted) {
        unawaited(analytics.logMoodDeleted());
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.entryDeletedMessage)));
      }
    } on Object catch (error, stackTrace) {
      unawaited(
        crashReporter.recordError(
          error,
          stackTrace,
          reason: 'delete_mood_failed',
          fatal: false,
        ),
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.deleteEntryError)));
    }
  }
}
