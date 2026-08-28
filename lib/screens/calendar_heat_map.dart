import 'package:flutter/material.dart';

import '../models/day_log.dart';
import '../theme/app_theme.dart';

class CalendarHeatMap extends StatelessWidget {
  const CalendarHeatMap({super.key, required this.log, required this.goal});

  final DayLog log;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 364));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, theme),
              const SizedBox(height: 16),
              _buildLegend(theme),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildHeatMap(theme, startDate, now),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          Container(
            decoration: AppDecorations.glass(),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Text('Activity', style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }

  Widget _buildLegend(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Less', style: theme.textTheme.bodyMedium),
          Row(
            children: [
              _legendBox(AppColors.surfaceLight),
              const SizedBox(width: 4),
              _legendBox(AppColors.primary.withValues(alpha: 0.2)),
              const SizedBox(width: 4),
              _legendBox(AppColors.primary.withValues(alpha: 0.4)),
              const SizedBox(width: 4),
              _legendBox(AppColors.primary.withValues(alpha: 0.7)),
              const SizedBox(width: 4),
              _legendBox(AppColors.primary),
            ],
          ),
          Text('More', style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _legendBox(Color color) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildHeatMap(ThemeData theme, DateTime startDate, DateTime endDate) {
    final weeks = <List<DateTime>>[];
    var current = startDate;
    // Align to start of week (Monday)
    current = current.subtract(Duration(days: current.weekday - 1));

    while (current.isBefore(endDate.add(const Duration(days: 1)))) {
      final week = <DateTime>[];
      for (int i = 0; i < 7; i++) {
        week.add(current.add(Duration(days: i)));
      }
      weeks.add(week);
      current = current.add(const Duration(days: 7));
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.glass(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMonthLabels(theme, weeks),
          const SizedBox(height: 4),
          Row(
            children: [
              const SizedBox(width: 32),
              ...List.generate(7, (i) {
                final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                return Expanded(
                  child: Center(
                    child: Text(
                      labels[i],
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 4),
          ...List.generate(weeks.length, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  const SizedBox(width: 32),
                  ...List.generate(7, (dayIndex) {
                    final day = weeks[weekIndex][dayIndex];
                    final count = log.countFor(day);
                    final isFuture = day.isAfter(endDate);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(1),
                        child: Tooltip(
                          message: isFuture
                              ? ''
                              : '${_formatDate(day)}: $count push-ups',
                          child: Container(
                            height: 14,
                            decoration: BoxDecoration(
                              color: isFuture
                                  ? Colors.transparent
                                  : _heatColor(count),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMonthLabels(ThemeData theme, List<List<DateTime>> weeks) {
    final monthPositions = <int, String>{};
    for (int i = 0; i < weeks.length; i++) {
      final firstDay = weeks[i][0];
      final monthName = _monthName(firstDay.month);
      if (!monthPositions.containsValue(monthName)) {
        monthPositions[i] = monthName;
      }
    }

    return SizedBox(
      height: 20,
      child: Row(
        children: List.generate(weeks.length, (i) {
          final label = monthPositions[i];
          return Expanded(
            child: label != null
                ? Text(
                    label,
                    style: theme.textTheme.labelMedium,
                  )
                : const SizedBox.shrink(),
          );
        }),
      ),
    );
  }

  Color _heatColor(int count) {
    if (count == 0) return AppColors.surfaceLight;
    if (count < 10) return AppColors.primary.withValues(alpha: 0.2);
    if (count < 25) return AppColors.primary.withValues(alpha: 0.4);
    if (count < 50) return AppColors.primary.withValues(alpha: 0.7);
    return AppColors.primary;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }
}
