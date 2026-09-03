import 'package:flutter/material.dart';

import '../services/achievements.dart';
import '../theme/app_theme.dart';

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
          child: Column(
            children: [
              _buildHeader(context, theme, unlocked, achievements.length),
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
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, int unlocked, int total) {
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
          Text('Achievements', style: theme.textTheme.titleLarge),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
            child: Text(
              '$unlocked / $total',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _statCard(theme, 'Total', '${stats.totalPushUps}', Icons.sports_gymnastics, AppColors.primary),
          const SizedBox(width: 10),
          _statCard(theme, 'Best Day', '${stats.bestDay}', Icons.emoji_events, AppColors.warning),
          const SizedBox(width: 10),
          _statCard(theme, 'Streak', '${stats.currentStreak}', Icons.local_fire_department, AppColors.accent),
          const SizedBox(width: 10),
          _statCard(theme, 'Days', '${stats.totalDaysActive}', Icons.calendar_today, AppColors.primaryLight),
        ],
      ),
    );
  }

  Widget _statCard(
      ThemeData theme, String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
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
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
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
            if (unlocked)
              Icon(
                Icons.check_circle,
                color: achievement.color,
                size: 22,
              )
            else
              Icon(
                Icons.lock_outline,
                color: AppColors.textMuted.withValues(alpha: 0.5),
                size: 22,
              ),
          ],
        ),
      ),
    );
  }
}
