import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get selectedDate => _selectedDate;

  int get total => _habits.length;

  int get doneCount => doneCountOn(_selectedDate);

  double get progress => _habits.isEmpty ? 0 : doneCount / _habits.length;

  int doneCountOn(DateTime date) {
    final day = DateUtils.dateOnly(date);
    var count = 0;
    for (final habit in _habits) {
      if (habit.isDoneOn(day)) {
        count++;
      }
    }
    return count;
  }

  void selectDate(DateTime date) {
    final day = DateUtils.dateOnly(date);
    if (DateUtils.isSameDay(day, _selectedDate)) {
      return;
    }
    _selectedDate = day;
    notifyListeners();
  }

  void toggleHabit(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(_selectedDate);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit(String name, String emoji, Color color) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(id: _nextId(), name: trimmed, emoji: emoji, color: color),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    var safeIndex = index;
    if (safeIndex < 0) {
      safeIndex = 0;
    } else if (safeIndex > _habits.length) {
      safeIndex = _habits.length;
    }
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  String _nextId() {
    _idCounter++;
    return 'habit-$_idCounter-${DateTime.now().microsecondsSinceEpoch}';
  }

  void _seed() {
    final today = DateUtils.dateOnly(DateTime.now());
    String key(int daysAgo) =>
        Habit.keyFor(DateTime(today.year, today.month, today.day - daysAgo));

    _habits.addAll(<Habit>[
      Habit(
        id: _nextId(),
        name: 'Drink water',
        emoji: '💧',
        color: const Color(0xFF0EA5E9),
        doneKeys: <String>{key(0), key(1), key(2), key(4)},
      ),
      Habit(
        id: _nextId(),
        name: 'Read 20 minutes',
        emoji: '📚',
        color: const Color(0xFF8B5CF6),
        doneKeys: <String>{key(1), key(2), key(3)},
      ),
      Habit(
        id: _nextId(),
        name: 'Exercise',
        emoji: '🏃',
        color: const Color(0xFFF97316),
        doneKeys: <String>{key(0), key(1), key(3), key(5)},
      ),
      Habit(
        id: _nextId(),
        name: 'Meditate',
        emoji: '🧘',
        color: const Color(0xFF22C55E),
        doneKeys: <String>{key(0), key(2)},
      ),
      Habit(
        id: _nextId(),
        name: 'Eat a veggie',
        emoji: '🥗',
        color: const Color(0xFFEC4899),
      ),
    ]);
  }
}
