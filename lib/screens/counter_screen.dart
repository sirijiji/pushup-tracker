import 'dart:async';

import 'package:flutter/material.dart';

import '../models/workout_session.dart';
import '../services/progression.dart';
import '../services/rep_counter.dart';
import '../theme/app_theme.dart';

class CounterScreen extends StatefulWidget {
  const CounterScreen({
    super.key,
    required this.counter,
    required this.initialPlan,
    required this.onSessionComplete,
  });

  final RepCounter counter;
  final ProgressivePlan initialPlan;

  final void Function(WorkoutSession session, ProgressivePlan newPlan)
      onSessionComplete;

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen>
    with SingleTickerProviderStateMixin {
  late final ProgressivePlan _plan = widget.initialPlan;
  StreamSubscription<int>? _sub;
  bool _running = false;
  bool _sensorReady = false;
  int _total = 0;
  int _setReps = 0;
  final List<int> _setHistory = [];
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _start();
  }

  Future<void> _start() async {
    final available = await widget.counter.available;
    if (!mounted) return;
    setState(() => _sensorReady = available);
    if (!available) return;
    _sub = widget.counter.reps.listen((_) => _onRep());
    await widget.counter.start();
    if (!mounted) return;
    setState(() => _running = true);
  }

  void _onRep() {
    setState(() {
      _total += 1;
      _setReps += 1;
    });
  }

  void _endSet() {
    if (_setReps <= 0) return;
    setState(() {
      _setHistory.add(_setReps);
      _setReps = 0;
    });
  }

  void _undoLast() {
    if (_total <= 0) return;
    setState(() {
      _total -= 1;
      _setReps = _setReps > 0 ? _setReps - 1 : 0;
    });
  }

  Future<void> _finish() async {
    await widget.counter.stop();
    _sub?.cancel();
    final reps = _setReps > 0 ? [..._setHistory, _setReps] : _setHistory;
    final session = WorkoutSession(day: DateTime.now(), setReps: reps);
    final newPlan = _plan.next(reps);
    widget.onSessionComplete(session, newPlan);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _sub?.cancel();
    widget.counter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targetReps = _plan.currentReps * _plan.sets;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Workout', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  if (_sensorReady)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Live',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (!_sensorReady)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: AppColors.warning,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Sensor unavailable — use the +1 button to log reps',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 20),
                    _buildCircleCounter(theme, targetReps),
                    const SizedBox(height: 20),
                    _buildSetInfo(theme),
                    if (_setHistory.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _buildSetHistory(theme),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildControlButton(
                          onPressed:
                              _running || _setReps > 0 ? _endSet : null,
                          label: 'End set',
                          icon: Icons.pause_circle_outline,
                          isPrimary: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildControlButton(
                          onPressed: _total > 0 ? _undoLast : null,
                          label: '-1',
                          icon: Icons.undo,
                          isPrimary: false,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildDoneButton(theme),
                  const SizedBox(height: 8),
                  Text(
                    'Target: ${_plan.currentReps} reps x ${_plan.sets} sets '
                    '(${_plan.minReps}-${_plan.maxReps})',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleCounter(ThemeData theme, int targetReps) {
    final progress =
        targetReps > 0 ? (_total / targetReps).clamp(0.0, 1.0) : 0.0;

    return GestureDetector(
      onTap: _onRep,
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _running ? _pulseAnimation.value : 1.0,
            child: child,
          );
        },
        child: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 220,
              height: 220,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 10,
                backgroundColor: AppColors.surfaceLight,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _total >= targetReps && targetReps > 0
                      ? AppColors.success
                      : AppColors.primary,
                ),
                strokeCap: StrokeCap.round,
              ),
            ),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.surfaceGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_total',
                  key: const Key('repTotal'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 72,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'reps',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.textSecondary,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  }

  Widget _buildSetInfo(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.repeat, color: AppColors.primary, size: 18),
          const SizedBox(width: 8),
          Text('Set: ', style: theme.textTheme.bodyMedium),
          Text(
            '$_setReps reps',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetHistory(ThemeData theme) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < _setHistory.length; i++)
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Set ${i + 1}: ${_setHistory[i]}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildControlButton({
    required VoidCallback? onPressed,
    required String label,
    required IconData icon,
    required bool isPrimary,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isPrimary
            ? AppColors.primary.withValues(alpha: 0.15)
            : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPrimary
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.surfaceLight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color:
                      isPrimary ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isPrimary
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoneButton(ThemeData theme) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppColors.accentGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _finish,
          borderRadius: BorderRadius.circular(16),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                'Done',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
