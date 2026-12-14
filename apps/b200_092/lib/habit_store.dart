import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime day) =>
      completedDates.contains(HabitStore.dateKey(day));

  void toggle(DateTime day) {
    final key = HabitStore.dateKey(day);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  int streakEndingOn(DateTime day) {
    var cursor = DateTime(day.year, day.month, day.day);
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isCompletedOn(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  static String dateKey(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return '${day.year}-$month-$date';
  }

  void _seed() {
    final today = DateTime.now();
    final base = DateTime(today.year, today.month, today.day);
    Set<String> previousDays(int count) => <String>{
          for (var i = 1; i <= count; i++)
            dateKey(base.subtract(Duration(days: i))),
        };

    _habits.addAll(<Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        icon: Icons.water_drop_outlined,
        color: const Color(0xFF29B6F6),
        completedDates: previousDays(5),
      ),
      Habit(
        id: 'move',
        name: 'Move for 30 minutes',
        icon: Icons.directions_run,
        color: const Color(0xFF66BB6A),
        completedDates: previousDays(2),
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        color: const Color(0xFFFFA726),
        completedDates: previousDays(1),
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 5 minutes',
        icon: Icons.self_improvement,
        color: const Color(0xFFAB47BC),
      ),
    ]);
  }

  void toggleToday(Habit habit) {
    habit.toggle(DateTime.now());
    notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void insertHabit(Habit habit, int index) {
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }

  int completedCount(DateTime day) =>
      _habits.where((Habit habit) => habit.isCompletedOn(day)).length;
}
