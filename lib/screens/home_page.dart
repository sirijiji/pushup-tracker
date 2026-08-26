import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/day_log.dart';
import '../models/workout_session.dart';
import '../services/achievements.dart';
import '../services/log_store.dart';
import '../services/progression.dart';
import '../services/proximity_rep_counter.dart';
import '../theme/app_theme.dart';
import 'achievements_screen.dart';
import 'body_weight_screen.dart';
import 'calendar_heat_map.dart';
import 'counter_screen.dart';
import 'progress_chart.dart';
import 'settings_screen.dart';
import 'workout_presets_screen.dart';
import '../models/body_weight.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});

  final LogStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late DayLog _log;
  late int _goal;
  late ProgressivePlan _plan;
  late final TextEditingController _goalController;
  late AnimationController _animController;
  late Animation<double> _pulseAnimation;

  DateTime get _todayKey => DayLog.dateKey(DateTime.now());

  @override
  void initState() {
    super.initState();
    _log = widget.store.load();
    _goal = widget.store.loadGoal();
    _plan = widget.store.loadPlan();
    _goalController = TextEditingController(text: '$_goal');
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _goalController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _addPushUps(int delta) {
    setState(() => _log.add(_todayKey, delta));
    widget.store.addPushUps(_todayKey, delta);
  }

  Future<void> _startWorkout() async {
    final counter = ProximityRepCounter();
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => CounterScreen(
          counter: counter,
          initialPlan: _plan,
          onSessionComplete: (session, newPlan) {
            _applySession(session, newPlan);
          },
        ),
        transitionsBuilder: (_, animation, __, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  void _applySession(WorkoutSession session, ProgressivePlan newPlan) {
    final count = session.totalReps;
    if (count > 0) {
      setState(() => _log.add(_todayKey, count));
      widget.store.addPushUps(_todayKey, count);
    }
    setState(() => _plan = newPlan);
    widget.store.setPlan(newPlan);
  }

  Future<void> _resetToday() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset today?'),
        content: const Text("This clears today's push-up count."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() => _log.reset(_todayKey));
      widget.store.resetDay(_todayKey);
    }
  }

  Future<void> _editGoal() async {
    _goalController.text = '$_goal';
    final goal = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Today's goal"),
        content: TextField(
          controller: _goalController,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Push-ups per day'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              int.tryParse(_goalController.text.trim()),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (goal != null && goal > 0) {
      setState(() => _goal = goal);
      widget.store.setGoal(goal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final todayCount = _log.countFor(_todayKey);
    final goalReached = _goal > 0 && todayCount >= _goal;
    final progress =
        _goal > 0 ? (todayCount / _goal).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(theme),
                    const SizedBox(height: 24),
                    _buildHeroCounter(theme, todayCount, progress, goalReached),
                    const SizedBox(height: 20),
                    _buildQuickActions(theme),
                    const SizedBox(height: 20),
                    _buildGoalCard(theme, todayCount, goalReached, progress),
                    const SizedBox(height: 20),
                    _buildViewProgressButton(theme),
                    const SizedBox(height: 16),
                    _buildQuickAccessGrid(theme),
                    const SizedBox(height: 24),
                    Text(
                      'Last 7 days',
                      style: theme.textTheme.titleSmall?.copyWith(
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              sliver: _buildHistoryList(theme),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE').format(DateTime.now()),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              'Push-up Tracker',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.fitness_center,
            color: AppColors.primary,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCounter(
      ThemeData theme, int todayCount, double progress, bool goalReached) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: goalReached ? _pulseAnimation.value : 1.0,
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32),
        decoration: BoxDecoration(
          gradient:
              goalReached ? AppColors.heroGradient : AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Today',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$todayCount',
              key: const Key('todayCount'),
              style: theme.textTheme.displayLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                goalReached ? 'Goal reached!' : '$todayCount / $_goal',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(ThemeData theme) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: _GradientButton(
            onPressed: _startWorkout,
            gradient: AppColors.accentGradient,
            icon: const Icon(Icons.sensors, color: Colors.white),
            label: 'Start workout',
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _OutlineCardButton(
                onPressed: () => _addPushUps(1),
                label: '+1',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _OutlineCardButton(
                onPressed: () => _addPushUps(10),
                label: '+10',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _OutlineCardButton(
                onPressed: _resetToday,
                label: 'Reset',
                isDestructive: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGoalCard(
      ThemeData theme, int todayCount, bool goalReached, double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: goalReached
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.surfaceLight,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (goalReached
                          ? AppColors.success
                          : AppColors.primary)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  goalReached ? Icons.check_circle : Icons.flag,
                  color: goalReached ? AppColors.success : AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Today's Goal", style: theme.textTheme.titleSmall),
                    Text(
                      '$todayCount / $_goal',
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _editGoal,
                icon: const Icon(Icons.edit_outlined, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surfaceLight,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          if (goalReached) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events_outlined,
                    color: AppColors.success,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Amazing! Keep pushing!',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildViewProgressButton(ThemeData theme) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProgressChart(log: _log, goal: _goal),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.warning.withValues(alpha: 0.15),
              AppColors.primary.withValues(alpha: 0.15),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.warning.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                color: AppColors.warning,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('View Progress', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(
                    'Check your push-up history and stats',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.warning,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessGrid(ThemeData theme) {
    final items = [
      _GridItem(Icons.calendar_month, 'Calendar', AppColors.primary, () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CalendarHeatMap(log: _log, goal: _goal),
        ));
      }),
      _GridItem(Icons.emoji_events, 'Achievements', AppColors.warning, () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => AchievementsScreen(stats: Stats(_log)),
        ));
      }),
      _GridItem(Icons.monitor_weight, 'Body Weight', AppColors.accent, () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => BodyWeightScreen(
            bodyWeightStore: BodyWeightStore(widget.store.prefs),
            dayLog: _log,
          ),
        ));
      }),
      _GridItem(Icons.fitness_center, 'Presets', AppColors.primaryLight, () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => WorkoutPresetsScreen(store: widget.store),
        ));
      }),
      _GridItem(Icons.settings, 'Settings', AppColors.textSecondary, () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SettingsScreen(store: widget.store),
        ));
      }),
    ];

    return GridView.count(
      crossAxisCount: 5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: items.map((item) => _buildGridItem(theme, item)).toList(),
    );
  }

  Widget _buildGridItem(ThemeData theme, _GridItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: item.color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: item.color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.icon, color: item.color, size: 22),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: item.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList(ThemeData theme) {
    final todayKey = _todayKey;
    final days = List.generate(
      7,
      (index) => DayLog.dateKey(todayKey.subtract(Duration(days: index))),
    );

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final day = days[index];
          final isToday = day == todayKey;
          final count = _log.countFor(day);
          final dayProgress =
              _goal > 0 ? (count / _goal).clamp(0.0, 1.0) : 0.0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isToday
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isToday
                      ? AppColors.primary.withValues(alpha: 0.3)
                      : AppColors.surfaceLight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        DateFormat('d').format(day),
                        style: TextStyle(
                          color: isToday
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isToday ? 'Today' : DateFormat('EEE').format(day),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isToday
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: dayProgress,
                            minHeight: 3,
                            backgroundColor: AppColors.surfaceLight,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              count >= _goal
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: count >= _goal
                          ? AppColors.success
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        childCount: days.length,
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.onPressed,
    required this.gradient,
    required this.icon,
    required this.label,
  });

  final VoidCallback onPressed;
  final Gradient gradient;
  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: gradient,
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
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: 10),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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

class _OutlineCardButton extends StatelessWidget {
  const _OutlineCardButton({
    required this.onPressed,
    required this.label,
    this.isDestructive = false,
  });

  final VoidCallback onPressed;
  final String label;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDestructive
              ? AppColors.error.withValues(alpha: 0.3)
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
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDestructive
                      ? AppColors.error
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GridItem {
  const _GridItem(this.icon, this.label, this.color, this.onTap);
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}
