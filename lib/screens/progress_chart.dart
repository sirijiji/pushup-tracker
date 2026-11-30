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
                _buildSummaryCards(theme, counts),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Last 14 days',
                      style: theme.textTheme.titleSmall?.copyWith(
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),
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

  Widget _buildSummaryCards(ThemeData theme, List<int> counts) {
    final total = counts.fold<int>(0, (a, b) => a + b);
    final avg = counts.isNotEmpty ? (total / counts.length).round() : 0;
    final best = counts.isNotEmpty
        ? counts.fold<int>(0, (a, b) => a > b ? a : b)
        : 0;
    final streak = _calculateStreak(counts);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ResponsiveColumns(
        columns: 4,
        children: [
          _summaryCard(theme, 'Total', '$total', AppColors.primaryForeground),
          _summaryCard(theme, 'Avg', '$avg', AppColors.accent),
          _summaryCard(theme, 'Best', '$best', AppColors.warning),
          _summaryCard(theme, 'Streak', '$streak', AppColors.success),
        ],
      ),
    );
  }

  Widget _summaryCard(
    ThemeData theme,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: AppDecorations.glass(
        borderColor: color.withValues(alpha: 0.15),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium,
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
                    final isMonday = day.weekday == 1;
                    final isToday = day == DayLog.dateKey(DateTime.now());
                    if (!isMonday && !isToday && index != 0) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        isToday ? 'T' : DateFormat('E').format(day),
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
