import 'package:flutter/material.dart';

import '../models/workout_presets.dart';
import '../services/log_store.dart';
import '../services/progression.dart';
import '../theme/app_theme.dart';

class WorkoutPresetsScreen extends StatefulWidget {
  const WorkoutPresetsScreen({super.key, required this.store});

  final LogStore store;

  @override
  State<WorkoutPresetsScreen> createState() => _WorkoutPresetsScreenState();
}

class _WorkoutPresetsScreenState extends State<WorkoutPresetsScreen> {
  String? _activePreset;

  @override
  void initState() {
    super.initState();
    _activePreset = widget.store.loadActivePreset();
  }

  void _selectPreset(WorkoutPreset preset) {
    setState(() => _activePreset = preset.name);
    widget.store.setActivePreset(preset.name);
    widget.store.setPlan(preset.plan);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${preset.name} activated!'),
        backgroundColor: preset.color,
      ),
    );
  }

  void _clearPreset() {
    setState(() => _activePreset = null);
    widget.store.setActivePreset(null);
    widget.store.setPlan(const ProgressivePlan());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reset to default plan'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceLight,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Workout Presets', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  if (_activePreset != null)
                    TextButton(
                      onPressed: _clearPreset,
                      child: const Text('Reset'),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (_activePreset != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: AppColors.accent, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        'Active: $_activePreset',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: WorkoutPreset.presets.length,
                itemBuilder: (context, index) {
                  final preset = WorkoutPreset.presets[index];
                  final isActive = _activePreset == preset.name;
                  return _buildPresetCard(theme, preset, isActive);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetCard(ThemeData theme, WorkoutPreset preset, bool isActive) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => _selectPreset(preset),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isActive
                ? preset.color.withValues(alpha: 0.1)
                : AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isActive
                  ? preset.color.withValues(alpha: 0.4)
                  : AppColors.surfaceLight,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: preset.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(preset.icon, color: preset.color, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preset.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: isActive ? preset.color : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      preset.description,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${preset.plan.sets} sets x ${preset.plan.minReps}-${preset.plan.maxReps} reps',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: preset.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Icon(Icons.radio_button_checked, color: preset.color, size: 22)
              else
                Icon(Icons.radio_button_unchecked, color: AppColors.surfaceLight, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
