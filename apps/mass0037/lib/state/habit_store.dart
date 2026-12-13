import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory state for the habit tracker.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get doneTodayCount =>
      _habits.where((habit) => habit.isDoneOn(DateTime.now())).length;

  int get totalCount => _habits.length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneTodayCount / _habits.length;

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      emoji: emoji.isEmpty ? '✅' : emoji,
    ));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggleToday(String id) => toggleOn(id, DateTime.now());

  void toggleOn(String id, DateTime day) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    final habit = _habits[index];
    final completions = Set<String>.of(habit.completions);
    final key = Habit.keyFor(day);
    if (!completions.remove(key)) completions.add(key);
    _habits[index] = habit.withCompletions(completions);
    notifyListeners();
  }

  /// Consecutive days ending today (or yesterday, if today is still undone)
  /// on which [habit] was completed.
  int streakFor(Habit habit) {
    var day = DateTime.now();
    if (!habit.isDoneOn(day)) day = day.subtract(const Duration(days: 1));
    var streak = 0;
    while (habit.isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  void _seed() {
    final today = DateTime.now();
    Habit habit(String name, String emoji, [List<int> daysAgoDone = const []]) {
      return Habit(
        id: 'seed-${_habits.length}',
        name: name,
        emoji: emoji,
        completions: {
          for (final daysAgo in daysAgoDone)
            Habit.keyFor(DateTime(today.year, today.month, today.day - daysAgo)),
        },
      );
    }

    _habits
      ..add(habit('Drink water', '💧', [1, 2, 3]))
      ..add(habit('Morning run', '🏃', [1, 2]))
      ..add(habit('Read 20 minutes', '📚', [2]))
      ..add(habit('Meditate', '🧘'));
  }
}
