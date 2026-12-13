import 'package:flutter/foundation.dart';

String dayKey(DateTime day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

class Habit {
  Habit({required this.id, required this.name, Set<String>? completedDays})
      : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final Set<String> completedDays;

  bool get isDoneToday => completedDays.contains(dayKey(DateTime.now()));

  int get streak {
    var day = DateTime.now();
    if (!completedDays.contains(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
      if (!completedDays.contains(dayKey(day))) return 0;
    }
    var count = 0;
    while (completedDays.contains(dayKey(day))) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = [
    Habit(id: 'h1', name: 'Drink water'),
    Habit(id: 'h2', name: 'Move for 30 minutes'),
    Habit(id: 'h3', name: 'Read 10 pages'),
  ];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get completedToday => _habits.where((h) => h.isDoneToday).length;

  void addHabit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(id: DateTime.now().microsecondsSinceEpoch.toString(), name: trimmed),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void toggleToday(Habit habit) {
    final key = dayKey(DateTime.now());
    if (habit.completedDays.contains(key)) {
      habit.completedDays.remove(key);
    } else {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }
}
