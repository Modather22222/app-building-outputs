import 'package:flutter/foundation.dart';

/// Stable yyyy-MM-dd key used to store per-day completion records.
String dateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completed,
  }) : _completed = completed ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> _completed;

  bool isDone(DateTime day) => _completed.contains(dateKey(day));

  void toggle(DateTime day) {
    final key = dateKey(day);
    if (!_completed.remove(key)) {
      _completed.add(key);
    }
  }

  /// Number of consecutive completed days counting back from [today].
  /// If today is not done yet, the streak is measured through yesterday.
  int streakAsOf(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!isDone(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isDone(day)) {
      count += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, DateTime? today})
      : _today = _dateOnly(today ?? DateTime.now()) {
    _habits.addAll(habits ?? _seedHabits(_today));
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];

  DateTime get today => _today;
  List<Habit> get habits => List.unmodifiable(_habits);
  int get total => _habits.length;
  int get completedCount => _habits.where((h) => h.isDone(_today)).length;
  double get progress => total == 0 ? 0 : completedCount / total;
  bool get allDone => total > 0 && completedCount == total;

  void toggle(Habit habit) {
    habit.toggle(_today);
    notifyListeners();
  }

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

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static List<Habit> _seedHabits(DateTime today) {
    String ago(int days) => dateKey(today.subtract(Duration(days: days)));
    return <Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completed: {ago(1), ago(2), ago(3)},
      ),
      Habit(
        id: 'read',
        name: 'Read 20 pages',
        emoji: '📚',
        completed: {ago(1), ago(2)},
      ),
      Habit(
        id: 'move',
        name: 'Exercise for 30 minutes',
        emoji: '🏃',
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 10 minutes',
        emoji: '🧘',
        completed: {ago(1)},
      ),
    ];
  }
}
