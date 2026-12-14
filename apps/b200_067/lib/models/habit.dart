import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<String> completedDays;

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime shiftDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int streak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = shiftDays(cursor, -1);
    }
    var count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = shiftDays(cursor, -1);
    }
    return count;
  }

  int doneInLastDays(DateTime today, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(shiftDays(today, -i))) {
        count++;
      }
    }
    return count;
  }
}
