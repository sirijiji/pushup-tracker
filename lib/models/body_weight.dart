import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class BodyWeight {
  BodyWeight({Map<DateTime, double>? entries})
    : _entries = {
        for (final entry in (entries ?? const {}).entries)
          DateTime(entry.key.year, entry.key.month, entry.key.day): entry.value,
      };

  final Map<DateTime, double> _entries;

  static DateTime _dateKey(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  double weightFor(DateTime day) => _entries[_dateKey(day)] ?? 0;

  void set(DateTime day, double weight) {
    _entries[_dateKey(day)] = weight;
  }

  Map<DateTime, double> get entries => Map.unmodifiable(_entries);

  String encode() => jsonEncode({
    for (final entry in _entries.entries)
      '${entry.key.year}-${entry.key.month.toString().padLeft(2, '0')}-${entry.key.day.toString().padLeft(2, '0')}':
          entry.value,
  });

  static BodyWeight decode(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('BodyWeight JSON must be a map');
    }
    return BodyWeight(
      entries: {
        for (final entry in decoded.entries)
          DateTime.parse(entry.key): (entry.value as num).toDouble(),
      },
    );
  }
}

class BodyWeightStore {
  BodyWeightStore(this._prefs);

  static const _key = 'body_weight';

  final SharedPreferences _prefs;

  BodyWeight load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return BodyWeight();
    try {
      return BodyWeight.decode(raw);
    } catch (_) {
      // Corrupt or hand-edited prefs should not brick the app.
      return BodyWeight();
    }
  }

  Future<void> set(DateTime day, double weight) async {
    final log = load();
    log.set(day, weight);
    await _prefs.setString(_key, log.encode());
  }

  double? latestWeight() {
    final log = load();
    if (log.entries.isEmpty) return null;
    final sorted = log.entries.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return sorted.last.value;
  }

  double? getRepWeight(int totalReps) {
    final weight = latestWeight();
    if (weight == null || weight <= 0) return null;
    // Estimate: each push-up lifts ~65% of body weight
    return totalReps * weight * 0.65;
  }
}
