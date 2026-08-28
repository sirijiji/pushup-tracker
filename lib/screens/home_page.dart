import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/body_weight.dart';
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
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.96, end: 1.02).animate(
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
        transitionsBuilder: (_, animation, animation2, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 450),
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
    final progress = _goal > 0 ? (todayCount / _goal).clamp(0.0, 1.0) : 0.0;
    final stats = Stats(_log);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(theme, stats),
                      const SizedBox(height: 24),
                      _buildHeroCounter(theme, todayCount, progress, goalReached),
                      const SizedBox(height: 20),
                      _buildWeeklyStats(theme),
                      const SizedBox(height: 20),
                      _buildQuickActions(theme),
                      const SizedBox(height: 20),
                      _buildGoalCard(theme, todayCount, goalReached, progress),
                      const SizedBox(height: 20),
                      _buildViewProgressButton(theme),
                      const SizedBox(height: 20),
                      _buildQuickAccessGrid(theme, stats),
                      const SizedBox(height: 28),
                      _buildSectionTitle(theme, 'Last 7 days'),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: _buildHistoryList(theme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, Stats stats) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good morning';
    } else if (hour < 17) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(greeting, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(
                'Time to push',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.local_fire_department,
                    color: AppColors.warning,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${stats.currentStreak} day streak',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.textPrimary.withValues(alpha: 0.08),
            ),
          ),
          child: const Icon(
            Icons.fitness_center,
            color: AppColors.primary,
            size: 24,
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
        padding: const EdgeInsets.symmetric(vertical: 36),
        decoration: BoxDecoration(
          gradient: goalReached ? AppColors.heroGradient : AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: const [
            AppColors.glowShadow,
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    goalReached ? Icons.emoji_events : Icons.today,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    goalReached ? 'Goal reached!' : 'Today',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '$todayCount',
              key: const Key('todayCount'),
              textAlign: TextAlign.center,
              style: theme.textTheme.displayLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'of $_goal push-ups',
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 44),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStats(ThemeData theme) {
    final stats = Stats(_log);
    final today = _todayKey;
    final thisWeekTotal = List.generate(7, (i) {
      final day = today.subtract(Duration(days: i));
      return _log.countFor(day);
    }).reduce((a, b) => a + b);

    final items = [
      _StatBadge(
        Icons.local_fire_department,
        '${stats.currentStreak}',
        'Streak',
        AppColors.warning,
      ),
      _StatBadge(
        Icons.whatshot,
        '$thisWeekTotal',
        'This week',
        AppColors.error,
      ),
      _StatBadge(
        Icons.emoji_events,
        '${stats.bestDay}',
        'Best day',
        AppColors.success,
      ),
      _StatBadge(
        Icons.sports_gymnastics,
        '${stats.totalPushUps}',
        'Total',
        AppColors.primary,
      ),
    ];

    return Row(
      children: items.map((item) => Expanded(child: _buildStatBadge(theme, item))).toList(),
    );
  }

  Widget _buildStatBadge(ThemeData theme, _StatBadge item) {
    return GestureDetector(
      onTap: () => _openAchievements(),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: AppDecorations.glass(),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: AppDecorations.iconPill(color: item.color),
              child: Icon(item.icon, color: item.color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              item.value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: item.color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }

  void _openAchievements() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AchievementsScreen(stats: Stats(_log)),
    ));
  }

  Widget _buildQuickActions(ThemeData theme) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: _GradientButton(
            onPressed: _startWorkout,
            gradient: AppColors.accentGradient,
            icon: const Icon(Icons.sensors, color: Colors.white, size: 22),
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
                icon: Icons.plus_one,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _OutlineCardButton(
                onPressed: () => _addPushUps(10),
                label: '+10',
                icon: Icons.add,
              ),
            ),
            const SizedBox(width: 10),
            _IconButton(
              onPressed: _resetToday,
              icon: Icons.restart_alt,
              color: AppColors.error,
              tooltip: 'Reset today',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGoalCard(
      ThemeData theme, int todayCount, bool goalReached, double progress) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDecorations.glass(
        borderColor: goalReached
            ? AppColors.success.withValues(alpha: 0.3)
            : AppColors.surfaceLight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: AppDecorations.iconPill(
                  color: goalReached ? AppColors.success : AppColors.primary,
                ),
                child: Icon(
                  goalReached ? Icons.check_circle : Icons.flag,
                  color: goalReached ? AppColors.success : AppColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Daily Goal", style: theme.textTheme.labelMedium),
                    Text(
                      '$todayCount / $_goal push-ups',
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              _IconButton(
                onPressed: _editGoal,
                icon: Icons.edit,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation<Color>(
                goalReached ? AppColors.success : AppColors.primary,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          if (goalReached) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.emoji_events,
                    color: AppColors.success,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Amazing! Keep pushing!',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.success,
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
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.warning.withValues(alpha: 0.15),
              AppColors.primary.withValues(alpha: 0.12),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: AppColors.warning.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: AppDecorations.iconPill(color: AppColors.warning),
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
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.warning,
                size: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessGrid(ThemeData theme, Stats stats) {
    final items = [
      _GridItem(Icons.calendar_month, 'Calendar', AppColors.primary, () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CalendarHeatMap(log: _log, goal: _goal),
        ));
      }),
      _GridItem(Icons.emoji_events, 'Badges', AppColors.warning, _openAchievements),
      _GridItem(Icons.monitor_weight, 'Weight', AppColors.accent, () {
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
    ];

    return Row(
      children: items
          .map((item) => Expanded(child: _buildGridItem(theme, item)))
          .toList(),
    );
  }

  Widget _buildGridItem(ThemeData theme, _GridItem item) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: AppDecorations.glass(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: AppDecorations.iconPill(color: item.color),
              child: Icon(item.icon, color: item.color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              item.label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            letterSpacing: 1.2,
            color: AppColors.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SettingsScreen(store: widget.store),
            ));
          },
          child: Row(
            children: [
              Icon(Icons.settings, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                'Settings',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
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
          final dayProgress = _goal > 0 ? (count / _goal).clamp(0.0, 1.0) : 0.0;
          final reached = count >= _goal && _goal > 0;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: AppDecorations.glass(
                borderColor: isToday
                    ? AppColors.primary.withValues(alpha: 0.3)
                    : AppColors.surfaceLight,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            DateFormat('d').format(day),
                            style: TextStyle(
                              color: isToday
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            DateFormat('E').format(day).toUpperCase(),
                            style: TextStyle(
                              color: isToday
                                  ? AppColors.primary.withValues(alpha: 0.7)
                                  : AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isToday ? 'Today' : DateFormat('EEEE').format(day),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isToday
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: dayProgress,
                            minHeight: 4,
                            backgroundColor: AppColors.surfaceLight,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              reached ? AppColors.success : AppColors.primary,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: reached ? AppColors.success : AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'reps',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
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
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        boxShadow: const [AppColors.accentGlow],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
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
    required this.icon,
  });

  final VoidCallback onPressed;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.surfaceLighter),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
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

class _IconButton extends StatelessWidget {
  const _IconButton({
    required this.onPressed,
    required this.icon,
    required this.color,
    this.tooltip,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final Color color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Icon(icon, color: color, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBadge {
  const _StatBadge(this.icon, this.value, this.label, this.color);
  final IconData icon;
  final String value;
  final String label;
  final Color color;
}

class _GridItem {
  const _GridItem(this.icon, this.label, this.color, this.onTap);
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
}
