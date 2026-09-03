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

class _HomePageState extends State<HomePage> {
  late DayLog _log;
  late int _goal;
  late ProgressivePlan _plan;
  late final TextEditingController _goalController;

  DateTime get _todayKey => DayLog.dateKey(DateTime.now());

  @override
  void initState() {
    super.initState();
    _log = widget.store.load();
    _goal = widget.store.loadGoal();
    _plan = widget.store.loadPlan();
    _goalController = TextEditingController(text: '$_goal');
  }

  @override
  void dispose() {
    _goalController.dispose();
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
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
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
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(theme, stats),
                      const SizedBox(height: 32),
                      _buildHeroCounter(theme, todayCount, progress, goalReached),
                      const SizedBox(height: 28),
                      _buildWeeklyStats(theme, stats),
                      const SizedBox(height: 28),
                      _buildQuickActions(theme),
                      const SizedBox(height: 28),
                      _buildGoalCard(theme, todayCount, goalReached, progress),
                      const SizedBox(height: 28),
                      _buildQuickAccessGrid(theme),
                      const SizedBox(height: 36),
                      _buildSectionHeader(theme, 'Recent Activity'),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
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
              Text(
                greeting,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Time to push',
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            _buildStreakBadge(theme, stats),
            const SizedBox(width: 10),
            _buildSettingsButton(theme),
          ],
        ),
      ],
    );
  }

  Widget _buildStreakBadge(ThemeData theme, Stats stats) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(
          color: AppColors.warning.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department,
            color: AppColors.warning,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            '${stats.currentStreak}',
            style: TextStyle(
              color: AppColors.warning,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsButton(ThemeData theme) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => SettingsScreen(store: widget.store),
        ));
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.settings,
          color: AppColors.textMuted,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildHeroCounter(
      ThemeData theme, int todayCount, double progress, bool goalReached) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        gradient: goalReached ? AppColors.heroGradient : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [AppColors.glowShadow],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
            child: Text(
              goalReached ? 'Goal reached' : 'Today',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '$todayCount',
            key: const Key('todayCount'),
            textAlign: TextAlign.center,
            style: theme.textTheme.displayLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 72,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'of $_goal push-ups',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyStats(ThemeData theme, Stats stats) {
    final today = _todayKey;
    final thisWeekTotal = List.generate(7, (i) {
      final day = today.subtract(Duration(days: i));
      return _log.countFor(day);
    }).reduce((a, b) => a + b);

    final items = [
      _StatItem('${stats.currentStreak}', 'Streak', AppColors.warning),
      _StatItem('$thisWeekTotal', 'This week', AppColors.accent),
      _StatItem('${stats.bestDay}', 'Best day', AppColors.success),
      _StatItem('${stats.totalPushUps}', 'Total', AppColors.info),
    ];

    return Row(
      children: items.map((item) => Expanded(child: _StatTile(theme, item))).toList(),
    );
  }

  Widget _buildGoalCard(
      ThemeData theme, int todayCount, bool goalReached, double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.glass(
        borderColor: goalReached
            ? AppColors.success.withValues(alpha: 0.2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: AppDecorations.iconPill(
                  color: goalReached ? AppColors.success : AppColors.accent,
                ),
                child: Icon(
                  goalReached ? Icons.check_circle : Icons.flag,
                  color: goalReached ? AppColors.success : AppColors.accent,
                  size: 18,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Goal',
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$todayCount / $_goal',
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _editGoal,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.edit,
                    color: AppColors.textMuted,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation<Color>(
                goalReached ? AppColors.success : AppColors.accent,
              ),
            ),
          ),
          if (goalReached) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.emoji_events,
                    color: AppColors.success,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Amazing! Keep pushing!',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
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

  Widget _buildQuickActions(ThemeData theme) {
    return Column(
      children: [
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
                onTap: _startWorkout,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.sensors, color: AppColors.background, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Start workout',
                        style: TextStyle(
                          color: AppColors.background,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSecondaryButton(
                onPressed: () => _addPushUps(1),
                label: '+1',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSecondaryButton(
                onPressed: () => _addPushUps(10),
                label: '+10',
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _resetToday,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  Icons.restart_alt,
                  color: AppColors.error,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSecondaryButton({
    required VoidCallback onPressed,
    required String label,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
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
      _GridItem(Icons.emoji_events, 'Badges', AppColors.warning, () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => AchievementsScreen(stats: Stats(_log)),
        ));
      }),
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
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: AppDecorations.glass(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: AppDecorations.iconPill(color: item.color),
              child: Icon(item.icon, color: item.color, size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title.toUpperCase(),
          style: theme.textTheme.titleSmall?.copyWith(
            letterSpacing: 1.5,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProgressChart(log: _log, goal: _goal),
            ));
          },
          child: Text(
            'View all',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: AppDecorations.glass(
                borderColor: isToday
                    ? AppColors.accent.withValues(alpha: 0.15)
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isToday
                          ? AppColors.accent.withValues(alpha: 0.1)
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
                                  ? AppColors.accent
                                  : AppColors.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            DateFormat('E').format(day).toUpperCase(),
                            style: TextStyle(
                              color: isToday
                                  ? AppColors.accent.withValues(alpha: 0.7)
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
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: dayProgress,
                            minHeight: 3,
                            backgroundColor: AppColors.surfaceLight,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              reached ? AppColors.success : AppColors.accent,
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
                      color: reached ? AppColors.success : AppColors.textPrimary,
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

class _StatItem {
  const _StatItem(this.value, this.label, this.color);
  final String value;
  final String label;
  final Color color;
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.theme, this.item);
  final ThemeData theme;
  final _StatItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: AppDecorations.glass(),
        child: Column(
          children: [
            Text(
              item.value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: item.color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
                letterSpacing: 0.3,
              ),
            ),
          ],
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
