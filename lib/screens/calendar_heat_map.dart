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
              const SizedBox(height: 20),
              _buildLegend(theme),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _buildHeatMap(theme, startDate, now),
                ),
              ),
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
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Text('Activity', style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }

  Widget _buildLegend(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Less',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              _legendBox(AppColors.surfaceLight),
              const SizedBox(width: 3),
              _legendBox(AppColors.accent.withValues(alpha: 0.15)),
              const SizedBox(width: 3),
              _legendBox(AppColors.accent.withValues(alpha: 0.35)),
              const SizedBox(width: 3),
              _legendBox(AppColors.accent.withValues(alpha: 0.6)),
              const SizedBox(width: 3),
              _legendBox(AppColors.accent),
            ],
          ),
          Text(
            'More',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendBox(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildHeatMap(ThemeData theme, DateTime startDate, DateTime endDate) {
    final weeks = <List<DateTime>>[];
    var current = startDate;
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
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 28),
              ...List.generate(7, (i) {
                final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                return Expanded(
                  child: Center(
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 6),
          ...List.generate(weeks.length, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  const SizedBox(width: 28),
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
                            height: 12,
                            decoration: BoxDecoration(
                              color: isFuture
                                  ? Colors.transparent
                                  : _heatColor(count),
                              borderRadius: BorderRadius.circular(2),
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
      height: 18,
      child: Row(
        children: List.generate(weeks.length, (i) {
          final label = monthPositions[i];
          return Expanded(
            child: label != null
                ? Text(
                    label,
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : const SizedBox.shrink(),
          );
        }),
      ),
    );
  }

  Color _heatColor(int count) {
    if (count == 0) return AppColors.surfaceLight;
    if (count < 10) return AppColors.accent.withValues(alpha: 0.15);
    if (count < 25) return AppColors.accent.withValues(alpha: 0.35);
    if (count < 50) return AppColors.accent.withValues(alpha: 0.6);
    return AppColors.accent;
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
