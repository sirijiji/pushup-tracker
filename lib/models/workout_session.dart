import 'package:intl/intl.dart';

/// A recorded workout session: which day, the per-set rep counts, and the
/// total. Persisted as part of the daily log info or on its own.
class WorkoutSession {
  WorkoutSession({
    required this.day,
    required this.setReps,
  });

  final DateTime day;

  /// Reps performed in each set, in order (e.g. [10, 9, 8]).
  final List<int> setReps;

  /// Total reps across all sets.
  int get totalReps => setReps.fold(0, (a, b) => a + b);

  /// Ignore partial/warm-up sets; this is the "working" set count.
  List<int> get workingSets => setReps;

  /// Serializes to a JSON-safe shape for SharedPreferences.
  Map<String, dynamic> toJson() => {
        'day': formatDay(day),
        'setReps': setReps,
      };

  /// Parses a session from a [Map] produced by [toJson].
  static WorkoutSession fromJson(Map<String, dynamic> json) => WorkoutSession(
        day: parseDay(json['day'] as String),
        setReps: (json['setReps'] as List).cast<int>(),
      );

  static final DateFormat _fmt = DateFormat('yyyy-MM-dd');
  static String formatDay(DateTime d) => _fmt.format(d);
  static DateTime parseDay(String s) => _fmt.parse(s);
}
