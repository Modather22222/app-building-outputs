import 'package:flutter/foundation.dart';

import 'habit.dart';

/// In-memory state for the habit tracker.
///
/// Everything lives for the current session only; no persistence or platform
/// channels are involved.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    String key(int daysAgo) => dayKey(today.subtract(Duration(days: daysAgo)));

    // Starter checklist so the app demonstrates streaks out of the box.
    _habits.addAll([
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completions: {key(1), key(2)},
      ),
      Habit(
        id: 'walk',
        name: 'Walk 30 minutes',
        emoji: '🚶',
        completions: {key(2), key(3)},
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        emoji: '📖',
        completions: {key(1)},
      ),
    ]);
  }

  final List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  int get doneToday => _habits.where((habit) => habit.isDoneToday).length;

  double get progress => total == 0 ? 0 : doneToday / total;

  void toggleToday(Habit habit) {
    final key = dayKey(DateTime.now());
    if (!habit.completions.remove(key)) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  void markAllDone() {
    final key = dayKey(DateTime.now());
    for (final habit in _habits) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  void resetToday() {
    final key = dayKey(DateTime.now());
    for (final habit in _habits) {
      habit.completions.remove(key);
    }
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  /// Removes the habit with [id] and returns it, or null when missing.
  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(Habit habit, int index) {
    final position = index < 0
        ? 0
        : (index > _habits.length ? _habits.length : index);
    _habits.insert(position, habit);
    notifyListeners();
  }
}
