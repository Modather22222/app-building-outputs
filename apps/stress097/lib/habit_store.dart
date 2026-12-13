import 'package:flutter/foundation.dart';

DateTime _normalize(DateTime d) => DateTime(d.year, d.month, d.day);

class Habit {
  Habit({required this.id, required this.name, Set<DateTime>? completions})
      : completions = (completions ?? <DateTime>{}).map(_normalize).toSet();

  final String id;
  final String name;
  final Set<DateTime> completions;

  bool isDoneOn(DateTime day) => completions.contains(_normalize(day));

  void toggleDay(DateTime day) {
    final d = _normalize(day);
    if (!completions.remove(d)) {
      completions.add(d);
    }
  }

  int streakOn(DateTime today) {
    var day = _normalize(today);
    if (!completions.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (completions.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get doneCount => completions.length;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    final today = _normalize(DateTime.now());
    DateTime daysAgo(int n) => today.subtract(Duration(days: n));
    _habits.addAll([
      Habit(
        id: '1',
        name: 'Drink 8 glasses of water',
        completions: {daysAgo(1), daysAgo(2), today},
      ),
      Habit(id: '2', name: 'Morning stretch', completions: {today}),
      Habit(id: '3', name: 'Read 10 pages'),
      Habit(id: '4', name: 'Walk 30 minutes', completions: {daysAgo(2)}),
    ]);
  }

  final List<Habit> _habits = [];
  var _nextId = 5;

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneToday {
    final today = _normalize(DateTime.now());
    return _habits.where((h) => h.isDoneOn(today)).length;
  }

  int get total => _habits.length;

  bool get allDoneToday => total > 0 && doneToday == total;

  void toggleToday(String id) {
    final habit = _habits.firstWhere((h) => h.id == id);
    habit.toggleDay(DateTime.now());
    notifyListeners();
  }

  void addHabit(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: '${_nextId++}', name: trimmed));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }
}
