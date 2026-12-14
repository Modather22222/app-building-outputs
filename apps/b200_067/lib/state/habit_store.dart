import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int doneCountOn(DateTime date) =>
      _habits.where((habit) => habit.isDoneOn(date)).length;

  int get totalCount => _habits.length;

  void addHabit({required String name, required String emoji}) {
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggleHabit(Habit habit, DateTime date) {
    habit.toggleOn(date);
    notifyListeners();
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));

    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDates: <String>{dateKey(today), dateKey(yesterday)},
      ),
      Habit(
        id: 'seed-stretch',
        name: 'Morning stretch',
        emoji: '🧘',
        completedDates: <String>{dateKey(today)},
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 20 pages',
        emoji: '📖',
      ),
    ]);
  }
}
