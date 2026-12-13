import 'package:flutter/foundation.dart';

import 'habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    const seedData = <(String, String)>[
      ('Morning stretch', '🧘'),
      ('Drink water', '💧'),
      ('Read 10 pages', '📖'),
      ('Walk outside', '🚶'),
    ];
    for (final (name, emoji) in seedData) {
      _habits.add(Habit(id: 'h${_nextId++}', name: name, emoji: emoji));
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = [];
  int _nextId = 1;

  String get todayKey => dayKey(_clock());

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneToday =>
      _habits.where((habit) => habit.isDoneOn(todayKey)).length;

  double get progressToday =>
      _habits.isEmpty ? 0 : doneToday / _habits.length;

  bool get allDoneToday => _habits.isNotEmpty && doneToday == _habits.length;

  void toggle(Habit habit) {
    habit.toggleDay(todayKey);
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(id: 'h${_nextId++}', name: trimmed, emoji: emoji));
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }
}
