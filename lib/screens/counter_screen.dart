import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/workout_session.dart';
import '../services/progression.dart';
import '../services/rep_counter.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/workout_artwork.dart';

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
  bool _reduceMotion = false;

  static const _defaultRestSeconds = 60;

  bool get _pulseActive => _running && _sensorReady && !_reduceMotion;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion != _reduceMotion) {
      _reduceMotion = reduceMotion;
      _syncPulse();
    }
  }

  void _syncPulse() {
    if (_pulseActive) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (_pulseController.isAnimating) {
      _pulseController
        ..stop()
        ..value = 0.5;
    }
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
    _syncPulse();
  }

  void _onRep() {
    HapticFeedback.lightImpact();
    if (!_reduceMotion) {
      _repAnimController
        ..reset()
        ..forward();
    }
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

  Future<void> _discard() async {
    _restTimer?.cancel();
    await widget.counter.stop();
    _sub?.cancel();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _handleBack() async {
    if (_total == 0) {
      await _discard();
      return;
    }
    final action = await showDialog<_LeaveAction>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave workout?'),
        content: Text(
          "You've logged $_total ${_total == 1 ? 'rep' : 'reps'} this session. "
          'Finish to save ${_total == 1 ? 'it' : 'them'}, or discard the session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Keep going'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _LeaveAction.discard),
            child: const Text('Discard'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _LeaveAction.finish),
            child: const Text('Finish & save'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (action) {
      case _LeaveAction.finish:
        await _finish();
      case _LeaveAction.discard:
        await _discard();
      case null:
        break;
    }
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
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: ContentWidth(
            maxWidth: 600,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final circleSize = isLandscape
                    ? (constraints.maxHeight * 0.42).clamp(140.0, 200.0)
                    : 280.0;
                final showArtwork =
                    !isLandscape && MediaQuery.sizeOf(context).height >= 760;

                return Column(
                  children: [
                    AppScreenHeader(
                      title: 'Workout',
                      trailing: _pulseActive
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(
                                  alpha: 0.08,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusFull,
                                ),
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
                            )
                          : null,
                    ),
                    if (!_sensorReady)
                      _buildSensorWarning(theme, compact: isLandscape),
                    Expanded(
                      child: isLandscape
                          ? _buildLandscapeBody(theme, targetReps, circleSize)
                          : _buildPortraitBody(
                              theme,
                              targetReps,
                              circleSize,
                              showArtwork,
                            ),
                    ),
                    _buildControls(theme, compact: isLandscape),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortraitBody(
    ThemeData theme,
    int targetReps,
    double circleSize,
    bool showArtwork,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, showArtwork ? 16 : 24, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showArtwork) ...[
              const WorkoutArtwork(),
              const SizedBox(height: 20),
            ],
            _buildCircleCounter(theme, targetReps, circleSize),
            const SizedBox(height: 32),
            if (_isResting) _buildRestTimer(theme) else _buildSetInfo(theme),
            if (_setHistory.isNotEmpty) ...[
              const SizedBox(height: 32),
              _buildSetHistory(theme),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLandscapeBody(
    ThemeData theme,
    int targetReps,
    double circleSize,
  ) {
    return Row(
      children: [
        Expanded(
          child: Center(
            child: _buildCircleCounter(theme, targetReps, circleSize),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isResting)
                  _buildRestTimer(theme)
                else
                  _buildSetInfo(theme),
                if (_setHistory.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildSetHistory(theme),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSensorWarning(ThemeData theme, {bool compact = false}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, compact ? 8 : 12, 20, 0),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(compact ? 10 : 14),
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

  Widget _buildCircleCounter(ThemeData theme, int targetReps, double size) {
    final progress = targetReps > 0
        ? (_total / targetReps).clamp(0.0, 1.0)
        : 0.0;
    final arcSize = size - 20;
    final innerSize = size - 60;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseActive ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: AnimatedBuilder(
        animation: _repScaleAnimation,
        builder: (context, child) {
          return Transform.scale(scale: _repScaleAnimation.value, child: child);
        },
        child: PressableScale(
          label: '$_total reps recorded. Add one rep',
          onTap: _addRep,
          pressedScale: 0.97,
          child: Container(
            width: size,
            height: size,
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
                  width: arcSize,
                  height: arcSize,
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
                  width: innerSize,
                  height: innerSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: size * 0.64,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$_total',
                          key: const Key('repTotal'),
                          textScaler: MediaQuery.textScalerOf(context)
                              .clamp(maxScaleFactor: 1.3),
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: 80,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            height: 1,
                          ),
                        ),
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
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusFull,
                          ),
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
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.15)),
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
          PressableScale(
            label: 'Skip rest',
            onTap: _skipRest,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              alignment: Alignment.center,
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
            child: const Icon(Icons.repeat, color: AppColors.accent, size: 16),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Current set: ',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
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

  Widget _buildControls(ThemeData theme, {bool compact = false}) {
    if (compact) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Row(
          children: [
            Expanded(flex: 3, child: _buildControlRow(gap: 8)),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: _buildFinishButton(compact: true)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          _buildControlRow(gap: 12),
          const SizedBox(height: 14),
          _buildFinishButton(),
          const SizedBox(height: 12),
          Text(
            'Target: ${_plan.currentReps} reps x ${_plan.sets} sets '
            '(${_plan.minReps}-${_plan.maxReps})',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildControlRow({required double gap}) {
    return Row(
      children: [
        Expanded(
          child: _buildControlButton(
            onPressed: !_isResting && _setReps > 0 ? _endSet : null,
            label: 'End set',
            icon: Icons.pause_circle,
            isActive: !_isResting && _setReps > 0,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _buildControlButton(
            onPressed: _total > 0 ? _undoLast : null,
            label: 'Undo',
            icon: Icons.undo,
            isActive: false,
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: _buildControlButton(
            onPressed: _sensorReady ? null : _addRep,
            label: '+1',
            icon: Icons.add,
            isActive: false,
          ),
        ),
      ],
    );
  }

  Widget _buildFinishButton({bool compact = false}) {
    return SizedBox(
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
              padding: EdgeInsets.symmetric(vertical: compact ? 14 : 16),
              child: Center(
                child: Text(
                  'Finish workout',
                  style: TextStyle(
                    color: AppColors.background,
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required VoidCallback? onPressed,
    required String label,
    required IconData icon,
    required bool isActive,
  }) {
    final enabled = onPressed != null;
    final foreground = !enabled
        ? AppColors.textMuted.withValues(alpha: 0.55)
        : isActive
        ? AppColors.accent
        : AppColors.textMuted;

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
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Column(
              children: [
                Icon(icon, size: 20, color: foreground),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: foreground,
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
}

enum _LeaveAction { discard, finish }
