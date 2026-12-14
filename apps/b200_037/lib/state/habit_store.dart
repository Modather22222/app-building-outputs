import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        _habits = habits ?? _seedHabits(clock?.call() ?? DateTime.now());

  final DateTime Function() _clock;
  final List<Habit> _habits;

  List<Habit> get habits => List.unmodifiable(_habits);

  DateTime get today {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  int get total => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  int get remaining => total - completedToday;

  double get progress => total == 0 ? 0 : completedToday / total;

  void toggleToday(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_habits.length}',
        name: trimmed,
        emoji: emoji,
        createdAt: today,
        accent: _habits.length % 6,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    if (_habits.remove(habit)) {
      notifyListeners();
    }
  }

  void insertHabit(Habit habit, int index) {
    final target = index.clamp(0, _habits.length);
    _habits.insert(target, habit);
    notifyListeners();
  }

  static List<Habit> _seedHabits(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);

    Habit build({
      required String id,
      required String name,
      required String emoji,
      required int streak,
      required int accent,
    }) {
      final habit = Habit(
        id: id,
        name: name,
        emoji: emoji,
        createdAt: DateTime(today.year, today.month, today.day - streak - 3),
        accent: accent,
      );
      for (var i = 1; i <= streak; i++) {
        habit.completedDays.add(
          Habit.dayKey(DateTime(today.year, today.month, today.day - i)),
        );
      }
      return habit;
    }

    return [
      build(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        streak: 6,
        accent: 0,
      ),
      build(
        id: 'seed-read',
        name: 'Read 20 minutes',
        emoji: '📚',
        streak: 3,
        accent: 1,
      ),
      build(
        id: 'seed-move',
        name: 'Exercise',
        emoji: '🏃',
        streak: 4,
        accent: 2,
      ),
      build(
        id: 'seed-mind',
        name: 'Meditate',
        emoji: '🧘',
        streak: 0,
        accent: 3,
      ),
    ];
  }
}
