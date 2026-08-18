import 'dart:convert';

import 'package:intl/intl.dart';

/// Pure-Dart model for the daily push-up log, persisted as a JSON map of
/// ISO local-date keys (`yyyy-MM-dd`) to counts.
class DayLog {
  DayLog({Map<DateTime, int>? entries})
    : _entries = {
        for (final entry in (entries ?? const {}).entries)
          dateKey(entry.key): entry.value,
      };

  final Map<DateTime, int> _entries;

  static final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  /// The device-local date-only value used as the map key.
  static DateTime dateKey(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  /// Formats [day] as the ISO local-date key, e.g. `2026-08-18`.
  static String formatKey(DateTime day) => _dateFormat.format(dateKey(day));

  /// Parses an ISO local-date key back into a device-local date-only [DateTime].
  static DateTime parseKey(String key) => _dateFormat.parse(key);

  /// The push-up count for [day], 0 when absent.
  int countFor(DateTime day) => _entries[dateKey(day)] ?? 0;

  /// Adds [delta] push-ups to [day]'s count.
  void add(DateTime day, int delta) {
    final key = dateKey(day);
    _entries[key] = countFor(key) + delta;
  }

  /// Clears [day]'s count.
  void reset(DateTime day) {
    _entries.remove(dateKey(day));
  }

  /// An unmodifiable view of the log's entries keyed by date-only [DateTime]s.
  Map<DateTime, int> get entries => Map.unmodifiable(_entries);

  /// Serializes the log to the SharedPreferences JSON string.
  String encode() => jsonEncode({
    for (final entry in _entries.entries) formatKey(entry.key): entry.value,
  });

  /// Parses a SharedPreferences JSON string back into a [DayLog].
  static DayLog decode(String json) {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'DayLog JSON must be a map of date keys to counts',
      );
    }
    return DayLog(
      entries: {
        for (final entry in decoded.entries)
          parseKey(entry.key): entry.value as int,
      },
    );
  }
}
