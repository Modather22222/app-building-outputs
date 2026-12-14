class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    this.accent = 0,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  final DateTime createdAt;
  final int accent;
  final Set<String> completedDays;

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.remove(key)) {
      completedDays.add(key);
    }
  }

  int currentStreak(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isCompletedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  List<bool> recentCompletion(DateTime today, {int days = 7}) {
    return List<bool>.generate(days, (index) {
      final offset = days - 1 - index;
      final date = DateTime(today.year, today.month, today.day - offset);
      return isCompletedOn(date);
    });
  }
}
