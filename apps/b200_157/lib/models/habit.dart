import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? doneKeys,
  }) : _doneKeys = doneKeys ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final Set<String> _doneKeys;

  static String keyFor(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isDoneOn(DateTime date) => _doneKeys.contains(keyFor(date));

  void toggle(DateTime date) {
    final key = keyFor(date);
    if (!_doneKeys.add(key)) {
      _doneKeys.remove(key);
    }
  }

  int streakEndingOn(DateTime date) {
    var cursor = DateUtils.dateOnly(date);
    if (!isDoneOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }
}
