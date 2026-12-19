import 'package:material_ui/material_ui.dart';

import '../models/day_log.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class CalendarHeatMap extends StatelessWidget {
  const CalendarHeatMap({super.key, required this.log, required this.goal});

  final DayLog log;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 364));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ContentWidth(
            maxWidth: 720,
            child: Column(
              children: [
                const AppScreenHeader(title: 'Activity'),
                const SizedBox(height: 20),
                _buildLegend(goal),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: _buildHeatMap(startDate, now),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(int goal) {
    final target = goal > 0 ? goal : 50;
    final labelStyle = TextStyle(
      color: AppColors.textMuted,
      fontSize: 11,
      fontWeight: FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('0', style: labelStyle),
          Row(
            children: [
              _legendBox(_heatColorForRatio(0)),
              const SizedBox(width: 3),
              _legendBox(_heatColorForRatio(0.25)),
              const SizedBox(width: 3),
              _legendBox(_heatColorForRatio(0.5)),
              const SizedBox(width: 3),
              _legendBox(_heatColorForRatio(0.75)),
              const SizedBox(width: 3),
              _legendBox(_heatColorForRatio(1)),
            ],
          ),
          Text('$target+', style: labelStyle),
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

  Widget _buildHeatMap(DateTime startDate, DateTime endDate) {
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

    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const gutter = 34.0;
    int? lastMonth;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppDecorations.glass(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: gutter),
              ...List.generate(7, (i) {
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
            final week = weeks[weekIndex];
            final weekMonth = week.last.month;
            final monthLabel = lastMonth == null || weekMonth != lastMonth
                ? _monthName(weekMonth)
                : null;
            lastMonth = weekMonth;

            final trackedDays = week
                .where((day) => !day.isAfter(endDate))
                .toList();
            final activeDays = trackedDays
                .where((day) => log.countFor(day) > 0)
                .length;
            final weekTotal = trackedDays.fold<int>(
              0,
              (sum, day) => sum + log.countFor(day),
            );
            final weekLabel = trackedDays.isEmpty
                ? null
                : 'Week of ${_formatDate(trackedDays.first)} to '
                      '${_formatDate(trackedDays.last)}: $activeDays active '
                      '${activeDays == 1 ? 'day' : 'days'}, '
                      '$weekTotal push-ups';

            return Semantics(
              container: true,
              label: weekLabel,
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: gutter,
                        child: monthLabel == null
                            ? null
                            : Text(
                                monthLabel,
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 10,
                                  height: 1,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                      ...List.generate(7, (dayIndex) {
                        final day = week[dayIndex];
                        final count = log.countFor(day);
                        final isFuture = day.isAfter(endDate);
                        if (isFuture) {
                          return const Expanded(
                            child: Padding(
                              padding: EdgeInsets.all(1),
                              child: SizedBox(height: 12),
                            ),
                          );
                        }

                        final reachedGoal = goal > 0 && count >= goal;
                        final label =
                            '${_formatDate(day)}: $count push-ups'
                            '${reachedGoal ? ', goal reached' : ''}';
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(1),
                            child: Tooltip(
                              message: label,
                              child: Container(
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _heatColor(count),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _heatColor(int count) {
    if (count <= 0) return AppColors.surfaceLight;
    final target = goal > 0 ? goal : 50;
    return _heatColorForRatio(count / target);
  }

  Color _heatColorForRatio(double ratio) {
    if (ratio <= 0) return AppColors.surfaceLight;
    final t = 0.22 + 0.78 * ratio.clamp(0.0, 1.0);
    return Color.lerp(AppColors.card, AppColors.accent, t)!;
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
