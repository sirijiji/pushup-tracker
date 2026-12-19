import 'package:material_ui/material_ui.dart';

import '../services/progression.dart';

class WorkoutPreset {
  const WorkoutPreset({
    required this.name,
    required this.description,
    required this.icon,
    required this.plan,
  });

  final String name;
  final String description;
  final IconData icon;
  final ProgressivePlan plan;

  static const List<WorkoutPreset> presets = [
    WorkoutPreset(
      name: 'Greyskull',
      description: 'Classic double progression: add a rep at 12.',
      icon: Icons.fitness_center,
      plan: ProgressivePlan(sets: 3, minReps: 8, maxReps: 12, currentReps: 8),
    ),
    WorkoutPreset(
      name: '500 Challenge',
      description: 'Hit 500 push-ups as fast as you can throughout the day.',
      icon: Icons.local_fire_department,
      plan: ProgressivePlan(
        sets: 10,
        minReps: 10,
        maxReps: 50,
        currentReps: 10,
      ),
    ),
    WorkoutPreset(
      name: 'Pyramid',
      description: 'Ten sets starting at one rep, adding reps as you progress.',
      icon: Icons.change_history,
      plan: ProgressivePlan(sets: 10, minReps: 1, maxReps: 10, currentReps: 1),
    ),
    WorkoutPreset(
      name: 'Endurance',
      description: 'Five sets of 20 reps.',
      icon: Icons.timer,
      plan: ProgressivePlan(sets: 5, minReps: 20, maxReps: 25, currentReps: 20),
    ),
    WorkoutPreset(
      name: 'Strength',
      description: 'Five heavy sets of 5 reps.',
      icon: Icons.sports_martial_arts,
      plan: ProgressivePlan(sets: 5, minReps: 5, maxReps: 8, currentReps: 5),
    ),
    WorkoutPreset(
      name: 'Volume',
      description: 'Four sets of 15 to 20 reps.',
      icon: Icons.view_timeline,
      plan: ProgressivePlan(sets: 4, minReps: 15, maxReps: 20, currentReps: 15),
    ),
  ];
}
