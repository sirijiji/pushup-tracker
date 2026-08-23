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

  final SharedPreferences _prefs;

  /// Loads the persisted log, defaulting to an empty log when absent or corrupt.
  DayLog load() {
    final raw = _prefs.getString(dailyLogKey);
    if (raw == null) return DayLog();
    try {
      return DayLog.decode(raw);
    } on FormatException {
      return DayLog();
    }
  }

  /// Loads the persisted goal, defaulting to [defaultGoal] when absent.
  int loadGoal() => _prefs.getInt(goalKey) ?? defaultGoal;

  /// Adds [delta] push-ups to [day] and persists the log.
  Future<void> addPushUps(DateTime day, int delta) async {
    final log = load();
    log.add(day, delta);
    await _prefs.setString(dailyLogKey, log.encode());
  }

  /// Clears [day]'s count and persists the log.
  Future<void> resetDay(DateTime day) async {
    final log = load();
    log.reset(day);
    await _prefs.setString(dailyLogKey, log.encode());
  }

  /// Persists the daily goal.
  Future<void> setGoal(int goal) async {
    await _prefs.setInt(goalKey, goal);
  }

  /// Loads the progressive plan, defaulting to 3 sets x 8-12 with a target of 8.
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

  /// Persists the progressive plan (the updated working target).
  Future<void> setPlan(ProgressivePlan plan) async {
    await _prefs.setInt(planSetsKey, plan.sets);
    await _prefs.setInt(planMinKey, plan.minReps);
    await _prefs.setInt(planMaxKey, plan.maxReps);
    await _prefs.setInt(planCurrentKey, plan.currentReps);
  }
}
