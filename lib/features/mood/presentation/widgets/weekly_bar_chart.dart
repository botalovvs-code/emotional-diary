import 'package:emotional_diary/features/mood/domain/entities/emotion.dart';
import 'package:emotional_diary/features/mood/domain/entities/weekly_stats.dart';
import 'package:emotional_diary/features/mood/presentation/l10n/emotion_localization.dart';
import 'package:emotional_diary/features/mood/presentation/theme/emotion_visuals.dart';
import 'package:emotional_diary/l10n/generated/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// Eight-column bar chart: one column per [Emotion], height = entry count.
///
/// The counter list below the chart repeats the same numbers as text for
/// accessibility and precise reading.
class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.stats});

  final WeeklyStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    final counts = <int>[
      for (final emotion in Emotion.values) stats.countByEmotion[emotion] ?? 0,
    ];
    final highestCount = counts.fold<int>(0, (max, count) {
      return count > max ? count : max;
    });
    final safeMax = highestCount == 0 ? 1 : highestCount;
    final interval = safeMax <= 4 ? 1 : (safeMax / 4).ceil();
    final maxY = ((safeMax + interval - 1) ~/ interval) * interval;
    final axisStyle = theme.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontSize: 11,
      fontWeight: FontWeight.w500,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = (constraints.maxWidth / Emotion.values.length * 0.42)
            .clamp(10.0, 22.0);

        return Semantics(
          container: true,
          label: l10n.chartSemanticsLabel,
          child: ExcludeSemantics(
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: maxY.toDouble(),
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => colorScheme.inverseSurface,
                    tooltipBorderRadius: BorderRadius.circular(10),
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final emotion = Emotion.values[group.x];
                      return BarTooltipItem(
                        '${emotion.label(l10n)}: ${rod.toY.round()}',
                        TextStyle(
                          color: colorScheme.onInverseSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      interval: interval.toDouble(),
                      getTitlesWidget: (value, meta) {
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            value.round().toString(),
                            style: axisStyle,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final index = value.round();
                        if (index < 0 || index >= Emotion.values.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          space: 8,
                          child: Text(
                            Emotion.values[index].emoji,
                            textScaler: TextScaler.noScaling,
                            style: const TextStyle(fontSize: 14, height: 1),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval.toDouble(),
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  for (var index = 0; index < Emotion.values.length; index++)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: counts[index].toDouble(),
                          width: barWidth,
                          color: Emotion.values[index].color,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: maxY.toDouble(),
                            color: colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
