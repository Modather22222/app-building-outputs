import 'package:flutter/foundation.dart';

String dayKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDays;

  bool isDoneOn(String day) => completedDays.contains(day);
}

class HabitStore extends ChangeNotifier {
  static int _idCounter = 0;

  static String _nextId() => 'habit-${_idCounter++}';

  HabitStore() : _habits = _seedHabits();

  final List<Habit> _habits;

  static List<Habit> _seedHabits() {
    final today = DateTime.now();
    String daysAgo(int n) => dayKey(today.subtract(Duration(days: n)));
    return [
      Habit(
        id: _nextId(),
        name: 'Drink water',
        emoji: '💧',
        completedDays: {daysAgo(0), daysAgo(1), daysAgo(2)},
      ),
      Habit(
        id: _nextId(),
        name: 'Read 20 minutes',
        emoji: '📖',
        completedDays: {daysAgo(1), daysAgo(2)},
      ),
      Habit(
        id: _nextId(),
        name: 'Morning stretch',
        emoji: '🧘',
        completedDays: {daysAgo(3)},
      ),
    ];
  }

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneToday {
    final today = dayKey(DateTime.now());
    return _habits.where((h) => h.isDoneOn(today)).length;
  }

  void toggleToday(String id) {
    final habit = _habits.singleWhere((h) => h.id == id);
    final today = dayKey(DateTime.now());
    if (!habit.completedDays.remove(today)) {
      habit.completedDays.add(today);
    }
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    _habits.add(Habit(id: _nextId(), name: name, emoji: emoji));
    notifyListeners();
  }

  Habit removeHabit(String id) {
    final habit = _habits.singleWhere((h) => h.id == id);
    _habits.remove(habit);
    notifyListeners();
    return habit;
  }

  void insertHabit(int index, Habit habit) {
    _habits
      ..insert(index.clamp(0, _habits.length), habit)
      ..removeWhere((h) => h != habit && h.id == habit.id);
    notifyListeners();
  }

  int streakOf(Habit habit) {
    var day = DateTime.now();
    day = DateTime(day.year, day.month, day.day);
    if (!habit.isDoneOn(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
      if (!habit.isDoneOn(dayKey(day))) return 0;
    }
    var streak = 0;
    while (habit.isDoneOn(dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
