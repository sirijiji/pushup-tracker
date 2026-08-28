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
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(theme),
              const SizedBox(height: 8),
              if (_activePreset != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: AppDecorations.glass(
                      borderColor: AppColors.accent.withValues(alpha: 0.3),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: AppDecorations.iconPill(color: AppColors.accent),
                          child: const Icon(Icons.check_circle, color: AppColors.accent, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Active: $_activePreset',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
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
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          Container(
            decoration: AppDecorations.glass(),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              color: AppColors.textPrimary,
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
    );
  }

  Widget _buildPresetCard(ThemeData theme, WorkoutPreset preset, bool isActive) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => _selectPreset(preset),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: AppDecorations.glass(
            borderColor: isActive
                ? preset.color.withValues(alpha: 0.4)
                : AppColors.surfaceLight,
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
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: preset.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${preset.plan.sets} sets x ${preset.plan.minReps}-${preset.plan.maxReps} reps',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: preset.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive)
                Icon(Icons.radio_button_checked, color: preset.color, size: 22)
              else
                Icon(Icons.radio_button_unchecked, color: AppColors.textMuted, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
