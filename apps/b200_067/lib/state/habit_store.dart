import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  static const int historyLimitDays = 60;

  final List<Habit> _habits = <Habit>[];
  late DateTime _selectedDate = Habit.dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => Habit.dateOnly(DateTime.now());

  DateTime get selectedDate => _selectedDate;

  bool get isToday => _selectedDate == today;

  bool get canGoBack =>
      today.difference(_selectedDate).inDays < historyLimitDays;

  bool get canGoForward => !isToday;

  int get completedCount =>
      _habits.where((habit) => habit.isDoneOn(_selectedDate)).length;

  int get totalCount => _habits.length;

  double get progress =>
      totalCount == 0 ? 0 : completedCount / totalCount;

  void selectDate(DateTime date) {
    final normalized = Habit.dateOnly(date);
    if (normalized.isAfter(today)) {
      return;
    }
    if (normalized == _selectedDate) {
      return;
    }
    _selectedDate = normalized;
    notifyListeners();
  }

  void previousDay() {
    selectDate(Habit.shiftDays(_selectedDate, -1));
  }

  void nextDay() {
    selectDate(Habit.shiftDays(_selectedDate, 1));
  }

  void toggleHabit(String id) {
    final habit = _habitById(id);
    if (habit == null) {
      return;
    }
    habit.toggle(_selectedDate);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void _seed() {
    final now = today;
    Set<String> daysAgo(List<int> offsets) =>
        offsets.map((offset) => Habit.dayKey(Habit.shiftDays(now, -offset))).toSet();

    _habits.addAll([
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        color: const Color(0xFF06B6D4),
        completedDays: daysAgo([0, 1, 2, 3, 4]),
      ),
      Habit(
        id: 'read',
        name: 'Read for 20 minutes',
        emoji: '📖',
        color: const Color(0xFF6366F1),
        completedDays: daysAgo([1, 2, 5]),
      ),
      Habit(
        id: 'move',
        name: 'Move your body',
        emoji: '🏃',
        color: const Color(0xFFF59E0B),
        completedDays: daysAgo([1, 3, 4, 6]),
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
        color: const Color(0xFF22C55E),
        completedDays: daysAgo([2, 6]),
      ),
    ]);
  }
}
