import 'package:material_ui/material_ui.dart';

import '../services/achievements.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.stats});

  final Stats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final achievements = stats.achievements;
    final unlocked = achievements.where((a) => a.unlocked).length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: ContentWidth(
            maxWidth: 720,
            child: Column(
              children: [
                AppScreenHeader(
                  title: 'Achievements',
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusFull,
                      ),
                    ),
                    child: Text(
                      '$unlocked / ${achievements.length}',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatsRow(theme),
                const SizedBox(height: 24),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: achievements.length,
                    itemBuilder: (context, index) {
                      return _buildAchievementTile(theme, achievements[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ResponsiveColumns(
        columns: 4,
        children: [
          _statCard(
            theme,
            'Total',
            '${stats.totalPushUps}',
            Icons.sports_gymnastics,
            AppColors.primaryForeground,
          ),
          _statCard(
            theme,
            'Best Day',
            '${stats.bestDay}',
            Icons.emoji_events,
            AppColors.warning,
          ),
          _statCard(
            theme,
            'Streak',
            '${stats.currentStreak}',
            Icons.local_fire_department,
            AppColors.accent,
          ),
          _statCard(
            theme,
            'Days',
            '${stats.totalDaysActive}',
            Icons.calendar_today,
            AppColors.info,
          ),
        ],
      ),
    );
  }

  Widget _statCard(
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
                fontSize: 18,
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

  Widget _buildAchievementTile(ThemeData theme, Achievement achievement) {
    final unlocked = achievement.unlocked;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppDecorations.glass(
          borderColor: unlocked
              ? achievement.color.withValues(alpha: 0.3)
              : AppColors.surfaceLight,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppDecorations.iconPill(
                color: unlocked ? achievement.color : AppColors.textMuted,
              ),
              child: Icon(
                achievement.icon,
                color: unlocked ? achievement.color : AppColors.textMuted,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: unlocked
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    achievement.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Semantics(
              label: unlocked ? 'Unlocked' : 'Locked',
              child: ExcludeSemantics(
                child: Icon(
                  unlocked ? Icons.check_circle : Icons.lock_outline,
                  color: unlocked
                      ? achievement.color
                      : AppColors.textMuted.withValues(alpha: 0.5),
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
