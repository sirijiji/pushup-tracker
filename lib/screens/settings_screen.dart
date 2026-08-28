import 'package:flutter/material.dart';

import '../services/log_store.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});

  final LogStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _reminderEnabled;
  late int _reminderHour;
  late int _reminderMinute;

  @override
  void initState() {
    super.initState();
    _reminderEnabled = widget.store.isReminderEnabled();
    _reminderHour = widget.store.reminderHour;
    _reminderMinute = widget.store.reminderMinute;
  }

  Future<void> _toggleReminder(bool value) async {
    setState(() => _reminderEnabled = value);
    if (value) {
      await NotificationService().scheduleDailyReminder(_reminderHour, _reminderMinute);
    } else {
      await NotificationService().cancelReminder();
    }
    await widget.store.setReminder(
      enabled: value,
      hour: _reminderHour,
      minute: _reminderMinute,
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
    );
    if (picked != null) {
      setState(() {
        _reminderHour = picked.hour;
        _reminderMinute = picked.minute;
      });
      await widget.store.setReminder(
        enabled: _reminderEnabled,
        hour: _reminderHour,
        minute: _reminderMinute,
      );
      if (_reminderEnabled) {
        await NotificationService().scheduleDailyReminder(_reminderHour, _reminderMinute);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStr =
        '${_reminderHour.toString().padLeft(2, '0')}:${_reminderMinute.toString().padLeft(2, '0')}';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppDecorations.glass(),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: AppDecorations.iconPill(color: AppColors.accent),
                            child: const Icon(
                              Icons.notifications_active,
                              color: AppColors.accent,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Daily Reminder',
                                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 17),
                                ),
                                Text(
                                  'Get reminded to do push-ups',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _reminderEnabled,
                            onChanged: _toggleReminder,
                            activeThumbColor: AppColors.accent,
                          ),
                        ],
                      ),
                      if (_reminderEnabled) ...[
                        const Divider(height: 24),
                        GestureDetector(
                          onTap: _pickTime,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: AppDecorations.iconPill(color: AppColors.primary),
                                child: const Icon(Icons.access_time, color: AppColors.primary, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Text('Reminder time', style: theme.textTheme.bodyLarge),
                              const Spacer(),
                              Text(
                                timeStr,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Notifications',
                  style: theme.textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppDecorations.glass(),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Reminders require notification permission. You can enable this in your device settings.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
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
          Text('Settings', style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}
