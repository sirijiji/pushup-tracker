import 'package:material_ui/material_ui.dart';

import '../services/log_store.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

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
  final _notifications = NotificationService();
  late final bool _notificationsSupported = _notifications.supportsReminders;
  bool _savingReminder = false;

  @override
  void initState() {
    super.initState();
    _reminderEnabled = widget.store.isReminderEnabled();
    _reminderHour = widget.store.reminderHour;
    _reminderMinute = widget.store.reminderMinute;
  }

  Future<bool> _writeReminder({required bool enabled}) async {
    if (enabled) {
      final scheduled = await _notifications.scheduleDailyReminder(
        _reminderHour,
        _reminderMinute,
      );
      if (!scheduled) return false;
    } else {
      await _notifications.cancelReminder();
    }
    await widget.store.setReminder(
      enabled: enabled,
      hour: _reminderHour,
      minute: _reminderMinute,
    );
    return true;
  }

  Future<void> _toggleReminder(bool value) async {
    if (_savingReminder) return;
    setState(() => _savingReminder = true);
    final saved = await _writeReminder(enabled: value);
    if (!mounted) return;
    setState(() {
      _savingReminder = false;
      // If enabling failed, the switch reports the real state.
      _reminderEnabled = value && saved;
    });
    if (value && !saved) {
      _showMessage(
        'Notifications are blocked. Allow them for Push-up Tracker in '
        'system settings to get reminders.',
      );
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
    );
    if (picked == null || !mounted) return;

    setState(() {
      _reminderHour = picked.hour;
      _reminderMinute = picked.minute;
      _savingReminder = true;
    });

    var saved = true;
    if (_reminderEnabled) {
      saved = await _notifications.scheduleDailyReminder(
        _reminderHour,
        _reminderMinute,
      );
    }
    if (!mounted) return;

    if (!saved) {
      setState(() {
        _savingReminder = false;
        _reminderEnabled = false;
      });
      await widget.store.setReminder(
        enabled: false,
        hour: _reminderHour,
        minute: _reminderMinute,
      );
      if (!mounted) return;
      _showMessage(
        'Could not update the reminder. Allow notifications for '
        'Push-up Tracker in system settings.',
      );
      return;
    }

    setState(() => _savingReminder = false);
    await widget.store.setReminder(
      enabled: _reminderEnabled,
      hour: _reminderHour,
      minute: _reminderMinute,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: AppColors.warning, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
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
          child: ContentWidth(
            maxWidth: 720,
            child: Column(
              children: [
                const AppScreenHeader(title: 'Settings'),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NOTIFICATIONS',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 16),
                        if (_notificationsSupported)
                          _buildReminderCard(theme, timeStr)
                        else
                          _buildUnsupportedCard(theme),
                        const SizedBox(height: 24),
                        _buildPermissionNote(theme),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReminderCard(ThemeData theme, String timeStr) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.glass(),
      child: Column(
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: AppDecorations.iconPill(color: AppColors.accent),
                  child: const Icon(
                    Icons.notifications_active,
                    color: AppColors.accent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Reminder',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Get reminded to do push-ups',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _reminderEnabled,
                  onChanged: _savingReminder ? null : _toggleReminder,
                  activeThumbColor: AppColors.accent,
                ),
              ],
            ),
          ),
          if (_reminderEnabled) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1),
            ),
            Semantics(
              button: true,
              label: 'Reminder time, $timeStr. Tap to change',
              onTap: _savingReminder ? null : _pickTime,
              excludeSemantics: true,
              child: InkWell(
                onTap: _savingReminder ? null : _pickTime,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: AppDecorations.iconPill(
                          color: AppColors.primaryForeground,
                        ),
                        child: const Icon(
                          Icons.access_time,
                          color: AppColors.primaryForeground,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Reminder time',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        timeStr,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.chevron_right,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUnsupportedCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecorations.glass(),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: AppDecorations.iconPill(color: AppColors.textMuted),
            child: const Icon(
              Icons.notifications_off_outlined,
              color: AppColors.textMuted,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Daily reminders are available on Android and iOS. '
              'Push-ups are still tracked locally on this device.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionNote(ThemeData theme) {
    final message = _notificationsSupported
        ? 'Reminders need notification permission. If no alert appears, '
              'allow notifications for Push-up Tracker in system settings.'
        : 'Your workout data never leaves this device.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: AppColors.textMuted, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
