import 'package:flutter/foundation.dart';

String _dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    Set<String>? completions,
  }) : completions = Set<String>.of(completions ?? const <String>{});

  final String id;
  final String name;
  final Set<String> completions;

  bool isDoneOn(String dayKey) => completions.contains(dayKey);

  bool get isDoneToday => isDoneOn(_dateKey(DateTime.now()));

  int currentStreak() {
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    if (!isDoneOn(_dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

class HabitTracker extends ChangeNotifier {
  HabitTracker() {
    addHabit('Morning stretch');
    addHabit('Drink 8 glasses of water');
    addHabit('Read 10 pages');
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get totalToday => _habits.length;

  int get completedToday => _habits.where((h) => h.isDoneToday).length;

  String? addHabit(String rawName) {
    final name = rawName.trim();
    if (name.isEmpty) {
      return 'Please enter a habit name.';
    }
    final exists =
        _habits.any((h) => h.name.toLowerCase() == name.toLowerCase());
    if (exists) {
      return '"$name" is already on your list.';
    }
    _habits.add(Habit(id: 'habit-${_nextId++}', name: name));
    notifyListeners();
    return null;
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  void toggleToday(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        final key = _dateKey(DateTime.now());
        if (habit.isDoneToday) {
          habit.completions.remove(key);
        } else {
          habit.completions.add(key);
        }
        break;
      }
    }
    notifyListeners();
  }
}
