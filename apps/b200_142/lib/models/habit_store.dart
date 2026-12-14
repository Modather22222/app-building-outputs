import 'package:flutter/foundation.dart';

import 'habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get completedToday =>
      _habits.where((habit) => habit.isDoneOn(DateTime.now())).length;

  int get totalHabits => _habits.length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  void _seed() {
    final now = DateTime.now();
    String day(int offset) =>
        Habit.dateKey(DateTime(now.year, now.month, now.day + offset));

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDates: <String>{day(-2), day(-1), day(0)},
      ),
      Habit(
        id: 'habit-read',
        name: 'Read for 20 minutes',
        emoji: '📚',
        completedDates: <String>{day(-4), day(-3), day(-2), day(-1)},
      ),
      Habit(
        id: 'habit-stretch',
        name: 'Stretch for 10 minutes',
        emoji: '🧘',
        completedDates: <String>{day(-1), day(0)},
      ),
      Habit(
        id: 'habit-walk',
        name: 'Walk 5,000 steps',
        emoji: '🏃',
      ),
    ]);
  }

  void toggleToday(Habit habit) {
    habit.toggleOn(DateTime.now());
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }
}
