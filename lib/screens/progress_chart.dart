import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/day_log.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class ProgressChart extends StatelessWidget {
  const ProgressChart({super.key, required this.log, required this.goal});

  final DayLog log;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DayLog.dateKey(DateTime.now());
    final days = List.generate(
      14,
      (index) => today.subtract(Duration(days: 13 - index)),
    );
    final counts = days.map((d) => log.countFor(d)).toList();
    final maxCount = [...counts, goal].fold<int>(0, (a, b) => a > b ? a : b);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ContentWidth(
            maxWidth: 720,
            child: Column(
              children: [
                const AppScreenHeader(title: 'Progress'),
                const SizedBox(height: 8),
                _buildSummary(theme, days, counts),
                const SizedBox(height: 24),
                _buildSectionHeader(theme, days),
                const SizedBox(height: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: _buildChart(theme, days, counts, maxCount),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(ThemeData theme, List<DateTime> days, List<int> counts) {
    final total = counts.fold<int>(0, (a, b) => a + b);
    final avg = counts.isNotEmpty ? (total / counts.length).round() : 0;
    final best = counts.isNotEmpty
        ? counts.fold<int>(0, (a, b) => a > b ? a : b)
        : 0;
    final streak = _calculateStreak(counts);

    Widget metric(String label, String value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 1.2),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
              height: 1.05,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              metric('TOTAL', '$total'),
              const SizedBox(width: 32),
              metric('DAILY AVG', '$avg'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Best day $best · Streak $streak ${streak == 1 ? 'day' : 'days'}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, List<DateTime> days) {
    final formatter = DateFormat('MMM d');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'LAST 14 DAYS',
            style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 1.5),
          ),
          Text(
            '${formatter.format(days.first)} to ${formatter.format(days.last)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  int _calculateStreak(List<int> counts) {
    int streak = 0;
    for (int i = counts.length - 1; i >= 0; i--) {
      if (counts[i] > 0) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  String _chartSummary(List<DateTime> days, List<int> counts) {
    final total = counts.fold<int>(0, (a, b) => a + b);
    final formatter = DateFormat('MMM d');
    final range =
        '${formatter.format(days.first)} to ${formatter.format(days.last)}';
    if (total == 0) {
      return 'Bar chart of push-ups for the last 14 days, $range. '
          'No push-ups logged.';
    }
    var bestIndex = 0;
    for (var i = 1; i < counts.length; i++) {
      if (counts[i] > counts[bestIndex]) bestIndex = i;
    }
    return 'Bar chart of push-ups for the last 14 days, $range. '
        'Total $total. Best day ${formatter.format(days[bestIndex])} with '
        '${counts[bestIndex]}. Daily goal $goal.';
  }

  Widget _buildChart(
    ThemeData theme,
    List<DateTime> days,
    List<int> counts,
    int maxCount,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.glass(),
      child: Semantics(
        label: _chartSummary(days, counts),
        image: true,
        excludeSemantics: true,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: math.max((maxCount * 1.2).ceilToDouble(), 10),
            minY: 0,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '${counts[groupIndex]}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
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
                  reservedSize: 32,
                  interval: maxCount > 0 ? (maxCount / 4).ceilToDouble() : 10,
                  getTitlesWidget: (value, meta) {
                    if (value == meta.max) {
                      return const SizedBox.shrink();
                    }
                    return Text(
                      value.toInt().toString(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= days.length) {
                      return const SizedBox.shrink();
                    }
                    final day = days[index];
                    final isToday = index == days.length - 1;
                    final isMid = index == days.length ~/ 2;
                    if (index != 0 && !isMid && !isToday) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      space: 8,
                      fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                      child: Text(
                        isToday ? 'Today' : DateFormat('MMM d').format(day),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isToday
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isToday
                              ? AppColors.accent
                              : AppColors.textSecondary,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxCount > 0
                  ? (maxCount / 4).ceilToDouble()
                  : 10,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppColors.surfaceLight.withValues(alpha: 0.5),
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                HorizontalLine(
                  y: goal.toDouble(),
                  color: AppColors.accent.withValues(alpha: 0.6),
                  strokeWidth: 2,
                  dashArray: [8, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                    labelResolver: (_) => 'Goal',
                  ),
                ),
              ],
            ),
            barGroups: List.generate(days.length, (index) {
              final count = counts[index];
              final isToday = days[index] == DayLog.dateKey(DateTime.now());
              final reachedGoal = count >= goal && goal > 0;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: count.toDouble(),
                    width: 12,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                    ),
                    color: reachedGoal
                        ? AppColors.success
                        : isToday
                        ? AppColors.accent
                        : AppColors.info,
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
