import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    with TickerProviderStateMixin {
  late final ProgressivePlan _plan = widget.initialPlan;
  StreamSubscription<int>? _sub;
  bool _running = false;
  bool _sensorReady = false;
  int _total = 0;
  int _setReps = 0;
  final List<int> _setHistory = [];
  bool _isResting = false;
  int _restSeconds = 0;
  Timer? _restTimer;

  late final AnimationController _pulseController;
  late final AnimationController _repAnimController;
  late final Animation<double> _pulseAnimation;
  late final Animation<double> _repScaleAnimation;

  static const _defaultRestSeconds = 60;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _repAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _repScaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _repAnimController, curve: Curves.easeOut),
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
    HapticFeedback.lightImpact();
    _repAnimController
      ..reset()
      ..forward();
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
      _isResting = true;
      _restSeconds = _defaultRestSeconds;
    });
    HapticFeedback.mediumImpact();
    _startRestTimer();
  }

  void _startRestTimer() {
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isResting) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_restSeconds > 0) {
          _restSeconds--;
        } else {
          _isResting = false;
          timer.cancel();
          HapticFeedback.mediumImpact();
        }
      });
    });
  }

  void _skipRest() {
    setState(() {
      _isResting = false;
      _restSeconds = 0;
    });
    _restTimer?.cancel();
  }

  void _addRep() {
    _onRep();
  }

  void _undoLast() {
    if (_total <= 0) return;
    setState(() {
      _total -= 1;
      _setReps = _setReps > 0 ? _setReps - 1 : 0;
    });
    HapticFeedback.lightImpact();
  }

  Future<void> _finish() async {
    _restTimer?.cancel();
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
    _repAnimController.dispose();
    _restTimer?.cancel();
    _sub?.cancel();
    widget.counter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final targetReps = _plan.currentReps * _plan.sets;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(theme),
            if (!_sensorReady) _buildSensorWarning(theme),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildCircleCounter(theme, targetReps),
                      const SizedBox(height: 24),
                      if (_isResting)
                        _buildRestTimer(theme)
                      else
                        _buildSetInfo(theme),
                      if (_setHistory.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _buildSetHistory(theme),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            _buildControls(theme),
          ],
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
          Text('Workout', style: theme.textTheme.titleLarge),
          const Spacer(),
          if (_sensorReady)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.25),
                ),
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
                  const SizedBox(width: 8),
                  Text(
                    'Live',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSensorWarning(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.warning.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: AppDecorations.iconPill(color: AppColors.warning),
              child: const Icon(
                Icons.info_outline,
                color: AppColors.warning,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Sensor unavailable. Tap the center counter or use +1 to log reps.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.warning,
                ),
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

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _running ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: AnimatedBuilder(
        animation: _repScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _repScaleAnimation.value,
            child: child,
          );
        },
        child: GestureDetector(
          onTap: _addRep,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.surfaceGradient,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x336C63FF),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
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
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.surface,
                        AppColors.surfaceLight,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$_total',
                      key: const Key('repTotal'),
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 80,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'reps',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (!_sensorReady)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Tap to add',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestTimer(ThemeData theme) {
    final minutes = (_restSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_restSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer, color: AppColors.accent, size: 20),
              const SizedBox(width: 10),
              Text(
                'Rest time',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$minutes:$seconds',
            style: theme.textTheme.displaySmall?.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _skipRest,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Skip rest',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppColors.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetInfo(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: AppDecorations.glass(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: AppDecorations.iconPill(color: AppColors.primary),
            child: const Icon(
              Icons.repeat,
              color: AppColors.primary,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Text('Current set: ', style: theme.textTheme.bodyMedium),
          Text(
            '$_setReps reps',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetHistory(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Completed sets',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < _setHistory.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Set ${i + 1}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_setHistory[i]}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildControls(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildControlButton(
                  onPressed: _isResting || _setReps > 0 ? _endSet : null,
                  label: 'End set',
                  icon: Icons.pause_circle_filled,
                  isPrimary: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildControlButton(
                  onPressed: _total > 0 ? _undoLast : null,
                  label: 'Undo',
                  icon: Icons.undo,
                  isPrimary: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildControlButton(
                  onPressed: _sensorReady ? null : _addRep,
                  label: '+1',
                  icon: Icons.plus_one,
                  isPrimary: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildDoneButton(theme),
          const SizedBox(height: 10),
          Text(
            'Target: ${_plan.currentReps} reps x ${_plan.sets} sets '
            '(${_plan.minReps}-${_plan.maxReps})',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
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
            ? AppColors.primary.withValues(alpha: 0.12)
            : AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: isPrimary
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.surfaceLighter,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isPrimary ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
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
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        boxShadow: const [AppColors.accentGlow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _finish,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Finish workout',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
