import 'package:intl/intl.dart';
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
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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

  Widget _buildAchievementTile(ThemeData theme, Achievement achievement) {
    final unlocked = achievement.unlocked;
    final numberFormat = NumberFormat.decimalPattern();
    final fraction = achievement.target > 0
        ? (achievement.progress / achievement.target).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppDecorations.glass(
          borderColor: unlocked
              ? AppColors.accent.withValues(alpha: 0.3)
              : AppColors.surfaceLight,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: AppDecorations.iconPill(
                color: unlocked ? AppColors.accent : AppColors.textMuted,
              ),
              child: Icon(
                achievement.icon,
                color: unlocked ? AppColors.accent : AppColors.textMuted,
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
                  if (!unlocked) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: fraction,
                              minHeight: 3,
                              backgroundColor: AppColors.surfaceLight,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${numberFormat.format(achievement.progress)} / '
                          '${numberFormat.format(achievement.target)}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: unlocked ? 'Unlocked' : 'Locked',
              child: ExcludeSemantics(
                child: Icon(
                  unlocked ? Icons.check_circle : Icons.lock_outline,
                  color: unlocked
                      ? AppColors.accent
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
