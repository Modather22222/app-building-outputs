import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, DateTime? today})
      : _habits = habits ?? _seedHabits(),
        _today = today ?? DateTime.now();

  final List<Habit> _habits;
  final DateTime _today;
  int _nextId = 100;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today => _today;

  int get totalCount => _habits.length;

  int get completedToday =>
      _habits.where((habit) => isDoneToday(habit)).length;

  double get progress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool isDoneToday(Habit habit) => habit.isDoneOn(dayKey(_today));

  void toggle(Habit habit) {
    final key = dayKey(_today);
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: 'h${_nextId++}', name: trimmed, emoji: emoji));
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((existing) => existing.id == habit.id);
    notifyListeners();
  }

  int streakFor(Habit habit) {
    var streak = 0;
    var cursor = _today;
    if (!habit.isDoneOn(dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (habit.isDoneOn(dayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static List<Habit> _seedHabits() {
    final now = DateTime.now();
    String ago(int days) => dayKey(now.subtract(Duration(days: days)));
    return [
      Habit(
        id: 'h1',
        name: 'Drink water',
        emoji: '💧',
        completedDays: {ago(1), ago(2), ago(3)},
      ),
      Habit(
        id: 'h2',
        name: 'Read 20 minutes',
        emoji: '📚',
        completedDays: {ago(1), ago(2)},
      ),
      Habit(
        id: 'h3',
        name: 'Exercise',
        emoji: '🏃',
        completedDays: {ago(2), ago(3), ago(4), ago(5)},
      ),
    ];
  }
}
