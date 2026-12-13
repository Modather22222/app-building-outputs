import 'package:flutter/foundation.dart';

String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

@immutable
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = Set<String>.of(completedDays ?? const <String>{});

  final String id;
  final String name;
  final String emoji;

  final Set<String> completedDays;

  bool isDoneOn(String key) => completedDays.contains(key);

  void toggleDay(String key) {
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int currentStreak(String todayKey) {
    var day = DateTime.parse(todayKey);
    if (!isDoneOn(todayKey)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(dayKey(day))) {
      streak += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
