import 'package:flutter/material.dart';

import '../utils/date_labels.dart';
import 'habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? _seedHabits();

  final List<Habit> _habits;
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalCount => _habits.length;

  int completedCount(DateTime date) =>
      _habits.where((Habit habit) => habit.isCompletedOn(date)).length;

  double progressFor(DateTime date) =>
      _habits.isEmpty ? 0 : completedCount(date) / _habits.length;

  int get topStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      if (habit.currentStreak > best) {
        best = habit.currentStreak;
      }
    }
    return best;
  }

  void toggleHabit(String id, DateTime date) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        habit.toggle(date);
        notifyListeners();
        return;
      }
    }
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final Habit habit = Habit(
      id: _newId(),
      name: name,
      emoji: emoji,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        habit.name = name;
        habit.emoji = emoji;
        habit.color = color;
        notifyListeners();
        return;
      }
    }
  }

  Habit? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    final int safeIndex = index < 0
        ? 0
        : (index > _habits.length ? _habits.length : index);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  String _newId() {
    _idCounter += 1;
    return 'habit_${DateTime.now().microsecondsSinceEpoch}_$_idCounter';
  }

  static List<Habit> _seedHabits() {
    final DateTime now = DateTime.now();
    DateTime daysAgo(int days) => shiftDays(now, -days);

    return <Habit>[
      Habit(
        id: 'seed_water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: const Color(0xFF2E9E9B),
        completedDays: <DateTime>{daysAgo(0), daysAgo(1), daysAgo(2)},
      ),
      Habit(
        id: 'seed_read',
        name: 'Read for 20 minutes',
        emoji: '📚',
        color: const Color(0xFF6C63FF),
        completedDays: <DateTime>{daysAgo(1), daysAgo(2)},
      ),
      Habit(
        id: 'seed_walk',
        name: 'Morning walk',
        emoji: '🏃',
        color: const Color(0xFFF2994A),
      ),
      Habit(
        id: 'seed_meditate',
        name: 'Meditate',
        emoji: '🧘',
        color: const Color(0xFFDB5A8A),
        completedDays: <DateTime>{daysAgo(0)},
      ),
    ];
  }
}
