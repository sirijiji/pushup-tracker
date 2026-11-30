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
                        _buildSummaryCards(
                          theme,
                          latestWeight,
                          todayCount,
                          estimatedVolume,
                        ),
                        const SizedBox(height: 20),
                        _buildLogInput(theme),
                        const SizedBox(height: 20),
                        if (_bodyWeight.entries.isNotEmpty)
                          _buildChart(theme)
                        else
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

  Widget _buildSummaryCards(
    ThemeData theme,
    double? latest,
    int todayCount,
    double? volume,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ResponsiveColumns(
        columns: 3,
        children: [
          _card(
            theme,
            'Weight',
            latest != null ? '${latest.toStringAsFixed(1)} kg' : '--',
            Icons.monitor_weight,
            AppColors.primaryForeground,
          ),
          _card(
            theme,
            'Today',
            '$todayCount reps',
            Icons.fitness_center,
            AppColors.accent,
          ),
          _card(
            theme,
            'Volume',
            volume != null ? '${volume.toStringAsFixed(0)} kg' : '--',
            Icons.scale,
            AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _card(
    ThemeData theme,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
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
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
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
              'Log your weight to track volume\nand relative strength',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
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
    // A single entry (range 0) and tight ranges still need vertical breathing
    // room, otherwise the line sits on an axis edge.
    final pad = range == 0 ? math.max(maxY * 0.05, 1.0) : range * 0.15;
    final dateFormatter = DateFormat('MMM d');
    final summary =
        'Line chart of body weight with ${sorted.length} '
        '${sorted.length == 1 ? 'entry' : 'entries'}. '
        'From ${dateFormatter.format(sorted.first.key)} at '
        '${sorted.first.value.toStringAsFixed(1)} kilograms to '
        '${dateFormatter.format(sorted.last.key)} at '
        '${sorted.last.value.toStringAsFixed(1)} kilograms. '
        'Lowest ${minY.toStringAsFixed(1)} kilograms, highest '
        '${maxY.toStringAsFixed(1)} kilograms.';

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
            SizedBox(
              height: 240,
              child: Semantics(
                label: summary,
                image: true,
                excludeSemantics: true,
                child: LineChart(
                  LineChartData(
                    minY: minY - pad,
                    maxY: maxY + pad,
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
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
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) => Text(
                            value.toStringAsFixed(0),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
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
