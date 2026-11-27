/// Statistics, ported 1:1 from the web app.
library;

import 'models.dart';

class HabitStats {
  const HabitStats({
    required this.totalActiveDays,
    required this.passedDays,
    required this.passRate,
    required this.totalReps,
    required this.avgPerDay,
    required this.currentStreak,
    required this.longestStreak,
  });
  final int totalActiveDays, passedDays, passRate, totalReps;
  final String avgPerDay;
  final int currentStreak, longestStreak;
}

/// JS Math.round for non-negative values (half rounds up).
int _round(double v) => (v + 0.5).floor();

HabitStats statsForHabit(HabitData data, Habit habit) {
  final keys =
      data.days.keys.where((k) => data.days[k]!.containsKey(habit.id)).toList()
        ..sort();
  var passed = 0, reps = 0, longest = 0, run = 0;
  for (final k in keys) {
    final n = data.days[k]![habit.id] ?? 0;
    reps += n;
    if (n >= habit.minimum) {
      passed++;
      run++;
      if (run > longest) longest = run;
    } else {
      run = 0;
    }
  }
  var current = 0;
  for (var i = keys.length - 1; i >= 0; i--) {
    if ((data.days[keys[i]]![habit.id] ?? 0) >= habit.minimum) {
      current++;
    } else {
      break;
    }
  }
  final total = keys.length;
  return HabitStats(
    totalActiveDays: total,
    passedDays: passed,
    passRate: total > 0 ? _round(passed / total * 100) : 0,
    totalReps: reps,
    avgPerDay: total > 0 ? (reps / total).toStringAsFixed(1) : '0.0',
    currentStreak: current,
    longestStreak: longest,
  );
}

class OverallStats {
  const OverallStats(
    this.totalActiveDays,
    this.firstKey,
    this.lastKey,
    this.passRate,
  );
  final int totalActiveDays;
  final String? firstKey, lastKey;
  final int passRate;
}

OverallStats overallStats(HabitData data) {
  final keys = data.days.keys.toList()..sort();
  var total = 0, passed = 0;
  for (final k in keys) {
    for (final h in data.habits) {
      final counts = data.days[k]!;
      if (counts.containsKey(h.id)) {
        total++;
        if ((counts[h.id] ?? 0) >= h.minimum) passed++;
      }
    }
  }
  return OverallStats(
    keys.length,
    keys.isEmpty ? null : keys.first,
    keys.isEmpty ? null : keys.last,
    total > 0 ? _round(passed / total * 100) : 0,
  );
}
