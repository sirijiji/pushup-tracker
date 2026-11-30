import 'package:shared_preferences/shared_preferences.dart';

import '../models/day_log.dart';
import 'progression.dart';

/// SharedPreferences-backed store for the push-up log, goal, and the
/// progressive plan (working target / sets / rep range).
class LogStore {
  LogStore(this._prefs);

  static const dailyLogKey = 'daily_log';
  static const goalKey = 'goal';
  static const defaultGoal = 50;
  static const planSetsKey = 'plan_sets';
  static const planMinKey = 'plan_min';
  static const planMaxKey = 'plan_max';
  static const planCurrentKey = 'plan_current';
  static const activePresetKey = 'active_preset';
  static const reminderEnabledKey = 'reminder_enabled';
  static const reminderHourKey = 'reminder_hour';
  static const reminderMinuteKey = 'reminder_minute';

  final SharedPreferences _prefs;

  SharedPreferences get prefs => _prefs;

  DayLog load() {
    final raw = _prefs.getString(dailyLogKey);
    if (raw == null) return DayLog();
    try {
      return DayLog.decode(raw);
    } catch (_) {
      // Corrupt or hand-edited prefs should not brick the app.
      return DayLog();
    }
  }

  int loadGoal() => _prefs.getInt(goalKey) ?? defaultGoal;

  Future<void> addPushUps(DateTime day, int delta) async {
    final log = load();
    log.add(day, delta);
    await _prefs.setString(dailyLogKey, log.encode());
  }

  Future<void> resetDay(DateTime day) async {
    final log = load();
    log.reset(day);
    await _prefs.setString(dailyLogKey, log.encode());
  }

  Future<void> setGoal(int goal) async {
    await _prefs.setInt(goalKey, goal);
  }

  ProgressivePlan loadPlan() {
    final p = ProgressivePlan(
      sets: _prefs.getInt(planSetsKey) ?? 3,
      minReps: _prefs.getInt(planMinKey) ?? 8,
      maxReps: _prefs.getInt(planMaxKey) ?? 12,
      currentReps: _prefs.getInt(planCurrentKey) ?? 8,
    );
    return ProgressivePlan(
      sets: p.sets >= 1 ? p.sets : 3,
      minReps: p.minReps >= 1 ? p.minReps : 8,
      maxReps: p.maxReps >= p.minReps ? p.maxReps : p.minReps,
      currentReps: p.currentReps >= p.minReps ? p.currentReps : p.minReps,
    );
  }

  Future<void> setPlan(ProgressivePlan plan) async {
    await _prefs.setInt(planSetsKey, plan.sets);
    await _prefs.setInt(planMinKey, plan.minReps);
    await _prefs.setInt(planMaxKey, plan.maxReps);
    await _prefs.setInt(planCurrentKey, plan.currentReps);
  }

  String? loadActivePreset() => _prefs.getString(activePresetKey);

  Future<void> setActivePreset(String? name) async {
    if (name == null) {
      await _prefs.remove(activePresetKey);
    } else {
      await _prefs.setString(activePresetKey, name);
    }
  }

  bool isReminderEnabled() => _prefs.getBool(reminderEnabledKey) ?? false;

  int get reminderHour => _prefs.getInt(reminderHourKey) ?? 18;

  int get reminderMinute => _prefs.getInt(reminderMinuteKey) ?? 0;

  Future<void> setReminder({
    required bool enabled,
    int hour = 18,
    int minute = 0,
  }) async {
    await _prefs.setBool(reminderEnabledKey, enabled);
    await _prefs.setInt(reminderHourKey, hour);
    await _prefs.setInt(reminderMinuteKey, minute);
  }
}
