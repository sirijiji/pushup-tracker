import 'package:material_ui/material_ui.dart';

import '../services/progression.dart';
import '../theme/app_theme.dart';

class WorkoutPreset {
  const WorkoutPreset({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.plan,
  });

  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final ProgressivePlan plan;

  static const List<WorkoutPreset> presets = [
    WorkoutPreset(
      name: 'Greyskull',
      description: 'Classic 3x8-12 double progression. When all sets hit 12, bump the target.',
      icon: Icons.fitness_center,
      color: AppColors.primaryForeground,
      plan: ProgressivePlan(sets: 3, minReps: 8, maxReps: 12, currentReps: 8),
    ),
    WorkoutPreset(
      name: '500 Challenge',
      description: 'Hit 500 push-ups as fast as you can throughout the day.',
      icon: Icons.local_fire_department,
      color: AppColors.error,
      plan: ProgressivePlan(
        sets: 10,
        minReps: 10,
        maxReps: 50,
        currentReps: 10,
      ),
    ),
    WorkoutPreset(
      name: 'Pyramid',
      description: 'Start at 1, go up to 10, back down. 55 total reps.',
      icon: Icons.change_history,
      color: AppColors.accent,
      plan: ProgressivePlan(sets: 10, minReps: 1, maxReps: 10, currentReps: 1),
    ),
    WorkoutPreset(
      name: 'Endurance',
      description: 'High reps, low rest. 5 sets of 20.',
      icon: Icons.timer,
      color: AppColors.warning,
      plan: ProgressivePlan(sets: 5, minReps: 20, maxReps: 25, currentReps: 20),
    ),
    WorkoutPreset(
      name: 'Strength',
      description: 'Heavy focus: 5 sets of 5 with long rest.',
      icon: Icons.sports_martial_arts,
      color: AppColors.success,
      plan: ProgressivePlan(sets: 5, minReps: 5, maxReps: 8, currentReps: 5),
    ),
    WorkoutPreset(
      name: 'Volume',
      description: 'Max volume day: 4 sets to near failure.',
      icon: Icons.view_timeline,
      color: AppColors.info,
      plan: ProgressivePlan(sets: 4, minReps: 15, maxReps: 20, currentReps: 15),
    ),
  ];
}
