import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/presentation/l10n/emotion_localization.dart';
import 'package:emotional_diary/features/mood/presentation/providers/mood_providers.dart';
import 'package:emotional_diary/features/mood/presentation/utils/date_time_formatting.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/emotion_avatar.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/empty_state.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/error_view.dart';
import 'package:emotional_diary/features/mood/presentation/widgets/weekly_bar_chart.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Weekly report tab: bar chart, per-emotion counters, average intensity and
/// the dominant emotion of the current Monday-to-Sunday week.
class WeeklyReportScreen extends ConsumerWidget {
  const WeeklyReportScreen({super.key, this.onAddRequested});

  /// Called from the empty state to switch to the add-entry tab.
  final VoidCallback? onAddRequested;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statsAsync = ref.watch(weeklyStatsProvider);

    return statsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        return ErrorView(
          key: const ValueKey<String>('weekly-report-error'),
          message: l10n.reportLoadError,
          retryLabel: l10n.retryButton,
          onRetry: () => ref.invalidate(weeklyStatsProvider),
        );
      },
      data: (stats) {
        if (stats.totalEntries == 0) {
          return _ReportEmptyState(l10n: l10n, onAddRequested: onAddRequested);
        }
        return _ReportContent(stats: stats);
      },
    );
  }
}

class _ReportEmptyState extends StatelessWidget {
  const _ReportEmptyState({required this.l10n, required this.onAddRequested});

  final AppLocalizations l10n;
  final VoidCallback? onAddRequested;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: EmptyState(
                  key: const ValueKey<String>('weekly-report-empty-state'),
                  icon: Icons.insights_rounded,
                  title: l10n.emptyReportTitle,
                  actionLabel: l10n.addButton,
                  onAction: onAddRequested,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReportContent extends StatelessWidget {
  const _ReportContent({required this.stats});

  final WeeklyStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final dominant = stats.dominantEmotion;
    final presentEmotions = <Emotion>[
      for (final emotion in Emotion.values)
        if ((stats.countByEmotion[emotion] ?? 0) > 0) emotion,
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.weeklyStatsTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                formatWeekRange(
                  context,
                  weekStart: stats.weekStart,
                  weekEnd: stats.weekEnd,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          l10n.chartTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 236,
                        child: WeeklyBarChart(
                          key: const ValueKey<String>('weekly-bar-chart'),
                          stats: stats,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.summaryTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SummaryRow(
                        icon: Icons.speed_rounded,
                        text:
                            '${l10n.averageIntensityLabel}: ${stats.averageIntensity.toStringAsFixed(1)}',
                      ),
                      if (dominant != null) ...[
                        const SizedBox(height: 10),
                        _SummaryRow(
                          icon: Icons.emoji_events_rounded,
                          text:
                              '${l10n.dominantEmotionLabel}: ${dominant.label(l10n)} 🎉',
                        ),
                      ],
                      const SizedBox(height: 10),
                      _SummaryRow(
                        icon: Icons.format_list_numbered_rounded,
                        text:
                            '${l10n.totalEntriesLabel}: ${stats.totalEntries}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.countsTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (
                        var index = 0;
                        index < presentEmotions.length;
                        index++
                      ) ...[
                        if (index > 0) const Divider(height: 16),
                        _EmotionCountRow(
                          emotion: presentEmotions[index],
                          count:
                              stats.countByEmotion[presentEmotions[index]] ?? 0,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 20, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmotionCountRow extends StatelessWidget {
  const _EmotionCountRow({required this.emotion, required this.count});

  final Emotion emotion;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        EmotionAvatar(emotion: emotion, size: 34),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '${emotion.label(l10n)}: $count',
            key: ValueKey<String>('emotion-count-${emotion.name}'),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
