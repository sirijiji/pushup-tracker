import 'package:material_ui/material_ui.dart';

import '../models/day_log.dart';

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.progress,
    required this.target,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int progress;
  final int target;
  final bool unlocked;
}

int _capped(int value, int target) {
  if (value < 0) return 0;
  return value > target ? target : value;
}

class Stats {
  Stats(this._log);

  final DayLog _log;

  int get currentStreak {
    int streak = 0;
    var day = DateTime.now();
    while (_log.countFor(day) > 0) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get longestStreak {
    if (_log.entries.isEmpty) return 0;
    final sorted = _log.entries.keys.toList()..sort();
    int longest = 0;
    int current = 1;
    for (int i = 1; i < sorted.length; i++) {
      final diff = sorted[i].difference(sorted[i - 1]).inDays;
      if (diff == 1) {
        current++;
      } else {
        if (current > longest) longest = current;
        current = 1;
      }
    }
    if (current > longest) longest = current;
    return longest;
  }

  int get bestDay {
    if (_log.entries.isEmpty) return 0;
    return _log.entries.values.fold<int>(0, (a, b) => a > b ? a : b);
  }

  int get totalPushUps {
    return _log.entries.values.fold<int>(0, (a, b) => a + b);
  }

  int get totalDaysActive => _log.entries.length;

  List<Achievement> get achievements {
    final streak = currentStreak;
    final bestStreak = streak > longestStreak ? streak : longestStreak;
    final total = totalPushUps;
    final best = bestDay;
    final days = totalDaysActive;

    Achievement make({
      required String id,
      required String title,
      required String description,
      required IconData icon,
      required int value,
      required int target,
    }) {
      final progress = _capped(value, target);
      return Achievement(
        id: id,
        title: title,
        description: description,
        icon: icon,
        progress: progress,
        target: target,
        unlocked: progress >= target,
      );
    }

    return [
      make(
        id: 'first_rep',
        title: 'First Rep',
        description: 'Complete your first push-up',
        icon: Icons.bolt,
        value: total,
        target: 1,
      ),
      make(
        id: 'ten_reps',
        title: 'Getting Started',
        description: 'Complete 10 push-ups in a day',
        icon: Icons.trending_up,
        value: best,
        target: 10,
      ),
      make(
        id: 'fifty_reps',
        title: 'Half Century',
        description: 'Complete 50 push-ups in a day',
        icon: Icons.star,
        value: best,
        target: 50,
      ),
      make(
        id: 'hundred_reps',
        title: 'Century',
        description: 'Complete 100 push-ups in a day',
        icon: Icons.emoji_events,
        value: best,
        target: 100,
      ),
      make(
        id: 'streak_3',
        title: 'Consistent',
        description: '3-day streak',
        icon: Icons.local_fire_department,
        value: bestStreak,
        target: 3,
      ),
      make(
        id: 'streak_7',
        title: 'Week Warrior',
        description: '7-day streak',
        icon: Icons.whatshot,
        value: bestStreak,
        target: 7,
      ),
      make(
        id: 'streak_30',
        title: 'Monthly Master',
        description: '30-day streak',
        icon: Icons.diamond,
        value: bestStreak,
        target: 30,
      ),
      make(
        id: 'total_1000',
        title: 'Thousand Club',
        description: '1,000 total push-ups',
        icon: Icons.military_tech,
        value: total,
        target: 1000,
      ),
      make(
        id: 'total_5000',
        title: 'Iron Will',
        description: '5,000 total push-ups',
        icon: Icons.shield,
        value: total,
        target: 5000,
      ),
      make(
        id: 'total_10000',
        title: 'Push-up Legend',
        description: '10,000 total push-ups',
        icon: Icons.workspace_premium,
        value: total,
        target: 10000,
      ),
      make(
        id: 'days_30',
        title: 'Dedicated',
        description: 'Work out 30 different days',
        icon: Icons.calendar_month,
        value: days,
        target: 30,
      ),
      make(
        id: 'days_100',
        title: 'Devoted',
        description: 'Work out 100 different days',
        icon: Icons.verified,
        value: days,
        target: 100,
      ),
    ];
  }
}
