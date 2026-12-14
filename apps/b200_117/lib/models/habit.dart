import 'package:flutter/material.dart';

import '../utils/date_labels.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<DateTime>? completedDays,
  }) : completedDays = completedDays ?? <DateTime>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<DateTime> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dateOnly(date));

  void toggle(DateTime date) {
    final DateTime key = dateOnly(date);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int get currentStreak {
    DateTime cursor = dateOnly(DateTime.now());
    if (!completedDays.contains(cursor)) {
      cursor = shiftDays(cursor, -1);
    }
    int streak = 0;
    while (completedDays.contains(cursor)) {
      streak += 1;
      cursor = shiftDays(cursor, -1);
    }
    return streak;
  }
}
