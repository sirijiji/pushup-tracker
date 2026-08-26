import 'package:flutter/material.dart';

import '../models/day_log.dart';

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool unlocked;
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

  int get thisWeekTotal {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    int total = 0;
    for (int i = 0; i < 7; i++) {
      total += _log.countFor(startOfWeek.add(Duration(days: i)));
    }
    return total;
  }

  int get thisMonthTotal {
    final now = DateTime.now();
    int total = 0;
    for (int day = 1; day <= now.day; day++) {
      total += _log.countFor(DateTime(now.year, now.month, day));
    }
    return total;
  }

  int get bestWeek {
    if (_log.entries.isEmpty) return 0;
    final now = DateTime.now();
    int best = 0;
    for (int w = 0; w < 52; w++) {
      final start = now.subtract(Duration(days: now.weekday - 1 + w * 7));
      int weekTotal = 0;
      for (int d = 0; d < 7; d++) {
        weekTotal += _log.countFor(start.add(Duration(days: d)));
      }
      if (weekTotal > best) best = weekTotal;
    }
    return best;
  }

  int get bestMonth {
    if (_log.entries.isEmpty) return 0;
    final now = DateTime.now();
    int best = 0;
    for (int m = 0; m < 12; m++) {
      final month = DateTime(now.year, now.month - m, 1);
      int monthTotal = 0;
      final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
      for (int d = 1; d <= daysInMonth; d++) {
        monthTotal += _log.countFor(DateTime(month.year, month.month, d));
      }
      if (monthTotal > best) best = monthTotal;
    }
    return best;
  }

  List<Achievement> get achievements {
    final streak = currentStreak;
    final total = totalPushUps;
    final best = bestDay;
    final days = totalDaysActive;

    return [
      Achievement(
        id: 'first_rep',
        title: 'First Rep',
        description: 'Complete your first push-up',
        icon: Icons.bolt,
        color: const Color(0xFFFFBE0B),
        unlocked: total >= 1,
      ),
      Achievement(
        id: 'ten_reps',
        title: 'Getting Started',
        description: 'Complete 10 push-ups in a day',
        icon: Icons.trending_up,
        color: const Color(0xFF6C63FF),
        unlocked: best >= 10,
      ),
      Achievement(
        id: 'fifty_reps',
        title: 'Half Century',
        description: 'Complete 50 push-ups in a day',
        icon: Icons.star,
        color: const Color(0xFF00D9A6),
        unlocked: best >= 50,
      ),
      Achievement(
        id: 'hundred_reps',
        title: 'Century',
        description: 'Complete 100 push-ups in a day',
        icon: Icons.emoji_events,
        color: const Color(0xFFFF6B6B),
        unlocked: best >= 100,
      ),
      Achievement(
        id: 'streak_3',
        title: 'Consistent',
        description: '3-day streak',
        icon: Icons.local_fire_department,
        color: const Color(0xFFFFBE0B),
        unlocked: streak >= 3 || longestStreak >= 3,
      ),
      Achievement(
        id: 'streak_7',
        title: 'Week Warrior',
        description: '7-day streak',
        icon: Icons.whatshot,
        color: const Color(0xFFFF6B6B),
        unlocked: streak >= 7 || longestStreak >= 7,
      ),
      Achievement(
        id: 'streak_30',
        title: 'Monthly Master',
        description: '30-day streak',
        icon: Icons.diamond,
        color: const Color(0xFF9D6BFF),
        unlocked: streak >= 30 || longestStreak >= 30,
      ),
      Achievement(
        id: 'total_1000',
        title: 'Thousand Club',
        description: '1,000 total push-ups',
        icon: Icons.military_tech,
        color: const Color(0xFF6C63FF),
        unlocked: total >= 1000,
      ),
      Achievement(
        id: 'total_5000',
        title: 'Iron Will',
        description: '5,000 total push-ups',
        icon: Icons.shield,
        color: const Color(0xFF00B4D8),
        unlocked: total >= 5000,
      ),
      Achievement(
        id: 'total_10000',
        title: 'Push-up Legend',
        description: '10,000 total push-ups',
        icon: Icons.workspace_premium,
        color: const Color(0xFFFFBE0B),
        unlocked: total >= 10000,
      ),
      Achievement(
        id: 'days_30',
        title: 'Dedicated',
        description: 'Work out 30 different days',
        icon: Icons.calendar_month,
        color: const Color(0xFF00D9A6),
        unlocked: days >= 30,
      ),
      Achievement(
        id: 'days_100',
        title: 'Devoted',
        description: 'Work out 100 different days',
        icon: Icons.verified,
        color: const Color(0xFFFF6B6B),
        unlocked: days >= 100,
      ),
    ];
  }
}
