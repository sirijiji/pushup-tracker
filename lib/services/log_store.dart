import 'package:shared_preferences/shared_preferences.dart';

import '../models/day_log.dart';

/// SharedPreferences-backed store for the push-up log and goal.
class LogStore {
  LogStore(this._prefs);

  static const dailyLogKey = 'daily_log';
  static const goalKey = 'goal';
  static const defaultGoal = 50;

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
}
