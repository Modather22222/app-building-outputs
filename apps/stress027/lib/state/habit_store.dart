import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory store of all habits and their completion state.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _habits.addAll(_seedHabits());
  }

  final List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get doneToday {
    final today = DateTime.now();
    return _habits.where((h) => h.isDoneOn(today)).length;
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji.isEmpty ? '✅' : emoji,
        completedDays: const {},
      ),
    );
    notifyListeners();
  }

  void toggleToday(String id) =>
      _replace(id, (habit) => habit.toggleDay(DateTime.now()));

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void _replace(String id, Habit Function(Habit) transform) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = transform(_habits[index]);
    notifyListeners();
  }

  static List<Habit> _seedHabits() => const [
        Habit(
          id: 'seed-water',
          name: 'Drink 8 glasses of water',
          emoji: '💧',
          completedDays: {},
        ),
        Habit(
          id: 'seed-stretch',
          name: 'Morning stretch',
          emoji: '🧘',
          completedDays: {},
        ),
        Habit(
          id: 'seed-read',
          name: 'Read 10 minutes',
          emoji: '📚',
          completedDays: {},
        ),
      ];
}
