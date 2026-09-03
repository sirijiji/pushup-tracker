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
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.97, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _repAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _repScaleAnimation = Tween<double>(begin: 1.0, end: 1.06).animate(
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
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildCircleCounter(theme, targetReps),
                      const SizedBox(height: 32),
                      if (_isResting)
                        _buildRestTimer(theme)
                      else
                        _buildSetInfo(theme),
                      if (_setHistory.isNotEmpty) ...[
                        const SizedBox(height: 32),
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
          Text('Workout', style: theme.textTheme.titleLarge),
          const Spacer(),
          if (_sensorReady)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Live',
                    style: TextStyle(
                      color: AppColors.success,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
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
          color: AppColors.warning.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.warning, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tap the center or use +1 to log reps',
                style: TextStyle(
                  color: AppColors.warning,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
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
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.1),
                  blurRadius: 60,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 260,
                  height: 260,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    backgroundColor: AppColors.surfaceLight,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _total >= targetReps && targetReps > 0
                          ? AppColors.success
                          : AppColors.accent,
                    ),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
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
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    if (!_sensorReady) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                        ),
                        child: Text(
                          'Tap to add',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Rest time',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$minutes:$seconds',
            style: theme.textTheme.displaySmall?.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _skipRest,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: Text(
                'Skip rest',
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: AppDecorations.glass(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: AppDecorations.iconPill(color: AppColors.accent),
            child: const Icon(
              Icons.repeat,
              color: AppColors.accent,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Current set: ',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 14,
            ),
          ),
          Text(
            '$_setReps reps',
            style: TextStyle(
              color: AppColors.accent,
              fontSize: 16,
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
          'COMPLETED SETS',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < _setHistory.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardElevated,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Set ${i + 1}',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_setHistory[i]}',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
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
                  icon: Icons.pause_circle,
                  isActive: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildControlButton(
                  onPressed: _total > 0 ? _undoLast : null,
                  label: 'Undo',
                  icon: Icons.undo,
                  isActive: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildControlButton(
                  onPressed: _sensorReady ? null : _addRep,
                  label: '+1',
                  icon: Icons.add,
                  isActive: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                boxShadow: [AppColors.accentGlow],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _finish,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'Finish workout',
                        style: TextStyle(
                          color: AppColors.background,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Target: ${_plan.currentReps} reps x ${_plan.sets} sets '
            '(${_plan.minReps}-${_plan.maxReps})',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required VoidCallback? onPressed,
    required String label,
    required IconData icon,
    required bool isActive,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isActive
            ? AppColors.accent.withValues(alpha: 0.08)
            : AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: isActive
              ? AppColors.accent.withValues(alpha: 0.2)
              : AppColors.surfaceLight,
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
                  size: 20,
                  color: isActive ? AppColors.accent : AppColors.textMuted,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppColors.accent : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
