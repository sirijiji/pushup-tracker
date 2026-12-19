import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/body_weight.dart';
import '../models/day_log.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class BodyWeightScreen extends StatefulWidget {
  const BodyWeightScreen({
    super.key,
    required this.bodyWeightStore,
    required this.dayLog,
  });

  final BodyWeightStore bodyWeightStore;
  final DayLog dayLog;

  @override
  State<BodyWeightScreen> createState() => _BodyWeightScreenState();
}

class _BodyWeightScreenState extends State<BodyWeightScreen> {
  late BodyWeight _bodyWeight;
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _bodyWeight = widget.bodyWeightStore.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _logWeight() async {
    final text = _controller.text.trim().replaceAll(',', '.');
    final weight = double.tryParse(text);
    if (weight == null) {
      setState(() => _errorText = 'Enter a number, for example 72.5');
      return;
    }
    if (weight <= 0 || weight > 500) {
      setState(() => _errorText = 'Enter a weight between 1 and 500 kg');
      return;
    }

    setState(() => _errorText = null);
    await widget.bodyWeightStore.set(DateTime.now(), weight);
    if (!mounted) return;
    setState(() => _bodyWeight = widget.bodyWeightStore.load());
    _controller.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Weight logged: ${weight.toStringAsFixed(1)} kg'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final latestWeight = widget.bodyWeightStore.latestWeight();
    final todayCount = widget.dayLog.countFor(DayLog.dateKey(DateTime.now()));
    final estimatedVolume = widget.bodyWeightStore.getRepWeight(todayCount);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ContentWidth(
            maxWidth: 720,
            child: Column(
              children: [
                const AppScreenHeader(title: 'Body Weight'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        _buildSummary(
                          theme,
                          latestWeight,
                          todayCount,
                          estimatedVolume,
                        ),
                        const SizedBox(height: 20),
                        _buildLogInput(theme),
                        const SizedBox(height: 20),
                        if (_bodyWeight.entries.isNotEmpty) ...[
                          _buildChart(theme),
                          const SizedBox(height: 20),
                          _buildRecentEntries(theme),
                        ] else
                          _buildEmptyState(theme),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(
    ThemeData theme,
    double? latest,
    int todayCount,
    double? volume,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LATEST',
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    latest != null ? '${latest.toStringAsFixed(1)} kg' : '--',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      height: 1.05,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'TODAY',
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$todayCount reps',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  volume != null
                      ? '${volume.toStringAsFixed(0)} kg lifted'
                      : 'Add weight to estimate load',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogInput(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  style: const TextStyle(color: AppColors.textPrimary),
                  onChanged: (_) {
                    if (_errorText != null) {
                      setState(() => _errorText = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter weight (kg)',
                    labelText: 'Weight in kilograms',
                    prefixIcon: const Icon(
                      Icons.monitor_weight,
                      color: AppColors.textSecondary,
                    ),
                    errorText: _errorText,
                  ),
                  onSubmitted: (_) => _logWeight(),
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                button: true,
                label: 'Log weight',
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    boxShadow: const [AppColors.accentGlow],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _logWeight,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: const SizedBox(
                        width: 52,
                        height: 52,
                        child: Icon(
                          Icons.check,
                          color: AppColors.background,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: AppDecorations.glass(),
              child: const Icon(
                Icons.monitor_weight_outlined,
                size: 56,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            Text('No weight data yet', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Log your weight to estimate the load you lift each day.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentEntries(ThemeData theme) {
    final sorted = _bodyWeight.entries.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    final recent = sorted.take(5).toList();
    final today = DayLog.dateKey(DateTime.now());
    final dateFormatter = DateFormat('EEE, MMM d');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RECENT WEIGH-INS',
            style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: AppDecorations.glass(),
            child: Column(
              children: [
                for (var i = 0; i < recent.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            recent[i].key == today
                                ? 'Today'
                                : dateFormatter.format(recent[i].key),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          '${recent[i].value.toStringAsFixed(1)} kg',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(ThemeData theme) {
    final sorted = _bodyWeight.entries.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final spots = sorted.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.value);
    }).toList();

    final rawMinY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final rawMaxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final range = rawMaxY - rawMinY;
    // A single entry (range 0) and tight ranges still need vertical breathing
    // room, otherwise the line sits on an axis edge.
    final pad = range == 0 ? math.max(rawMaxY * 0.05, 1.0) : range * 0.15;
    final chartMinY = (rawMinY - pad).floorToDouble();
    final chartMaxY = (rawMaxY + pad).ceilToDouble();
    final yInterval = math.max(
      1.0,
      ((chartMaxY - chartMinY) / 4).ceilToDouble(),
    );
    final dateFormatter = DateFormat('MMM d');
    final summary =
        'Line chart of body weight with ${sorted.length} '
        '${sorted.length == 1 ? 'entry' : 'entries'}. '
        'From ${dateFormatter.format(sorted.first.key)} at '
        '${sorted.first.value.toStringAsFixed(1)} kilograms to '
        '${dateFormatter.format(sorted.last.key)} at '
        '${sorted.last.value.toStringAsFixed(1)} kilograms. '
        'Lowest ${rawMinY.toStringAsFixed(1)} kilograms, highest '
        '${rawMaxY.toStringAsFixed(1)} kilograms.';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppDecorations.glass(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WEIGHT TREND',
              style: theme.textTheme.titleSmall?.copyWith(letterSpacing: 1.5),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 240,
              child: Semantics(
                label: summary,
                image: true,
                excludeSemantics: true,
                child: LineChart(
                  LineChartData(
                    minY: chartMinY,
                    maxY: chartMaxY,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: yInterval,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: AppColors.surfaceLight.withValues(alpha: 0.5),
                        strokeWidth: 1,
                      ),
                    ),
                    titlesData: FlTitlesData(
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
                          interval: yInterval,
                          minIncluded: false,
                          maxIncluded: false,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            space: 6,
                            child: Text(
                              value.toStringAsFixed(0),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 26,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final index = value.round();
                            if (value != index.toDouble() ||
                                index < 0 ||
                                index >= sorted.length) {
                              return const SizedBox.shrink();
                            }
                            final isFirst = index == 0;
                            final isLast = index == sorted.length - 1;
                            final isMiddle =
                                sorted.length > 2 &&
                                index == sorted.length ~/ 2;
                            if (!isFirst && !isMiddle && !isLast) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              space: 6,
                              fitInside: SideTitleFitInsideData.fromTitleMeta(
                                meta,
                              ),
                              child: Text(
                                dateFormatter.format(sorted[index].key),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: AppColors.accent,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, bar, index) =>
                              FlDotCirclePainter(
                                radius: 4,
                                color: AppColors.accent,
                                strokeWidth: 2,
                                strokeColor: AppColors.background,
                              ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.accent.withValues(alpha: 0.12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
