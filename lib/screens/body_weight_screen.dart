import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/body_weight.dart';
import '../models/day_log.dart';
import '../theme/app_theme.dart';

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

  void _logWeight() async {
    final text = _controller.text.trim();
    final weight = double.tryParse(text);
    if (weight == null || weight <= 0) return;

    await widget.bodyWeightStore.set(DateTime.now(), weight);
    setState(() => _bodyWeight = widget.bodyWeightStore.load());
    _controller.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Weight logged: ${weight.toStringAsFixed(1)} kg'),
          backgroundColor: AppColors.success,
        ),
      );
    }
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
          child: Column(
            children: [
              _buildHeader(theme),
              const SizedBox(height: 16),
              _buildSummaryCards(theme, latestWeight, todayCount, estimatedVolume),
              const SizedBox(height: 20),
              _buildLogInput(theme),
              const SizedBox(height: 20),
              Expanded(
                child: _bodyWeight.entries.isNotEmpty
                    ? _buildChart(theme)
                    : _buildEmptyState(theme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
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
          Text('Body Weight', style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(
      ThemeData theme, double? latest, int todayCount, double? volume) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _card(theme, 'Weight', latest != null ? '${latest.toStringAsFixed(1)} kg' : '--', Icons.monitor_weight, AppColors.primary),
          const SizedBox(width: 10),
          _card(theme, 'Today', '$todayCount reps', Icons.fitness_center, AppColors.accent),
          const SizedBox(width: 10),
          _card(theme, 'Volume', volume != null ? '${volume.toStringAsFixed(0)} kg' : '--', Icons.scale, AppColors.warning),
        ],
      ),
    );
  }

  Widget _card(ThemeData theme, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: AppDecorations.glass(
          borderColor: color.withValues(alpha: 0.15),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: AppDecorations.iconPill(color: color),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildLogInput(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Enter weight (kg)',
                hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5)),
                prefixIcon: const Icon(Icons.monitor_weight, color: AppColors.textSecondary),
              ),
              onSubmitted: (_) => _logWeight(),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              boxShadow: const [AppColors.glowShadow],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _logWeight,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Icon(Icons.check, color: Colors.white, size: 24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: AppDecorations.glass(),
            child: Icon(Icons.monitor_weight_outlined, size: 56, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Text('No weight data yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Log your weight to track volume\nand relative strength',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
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

    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final range = maxY - minY;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppDecorations.glass(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weight Trend', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Expanded(
              child: LineChart(
                LineChartData(
                  minY: (minY - range * 0.1).ceilToDouble(),
                  maxY: (maxY + range * 0.1).ceilToDouble(),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.surfaceLight.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) => Text(
                          value.toStringAsFixed(0),
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
                        ),
                      ),
                    ),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.primary,
                          strokeWidth: 2,
                          strokeColor: AppColors.background,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.primary.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
