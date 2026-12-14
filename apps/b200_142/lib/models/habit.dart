class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  final Set<String> completedDates;

  static String dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime _shiftDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  bool isDoneOn(DateTime date) => completedDates.contains(dateKey(date));

  void toggleOn(DateTime date) {
    final key = dateKey(date);
    if (!completedDates.remove(key)) {
      completedDates.add(key);
    }
  }

  int get currentStreak {
    var streak = 0;
    var cursor = DateTime.now();
    if (!isDoneOn(cursor)) {
      cursor = _shiftDays(cursor, -1);
    }
    while (isDoneOn(cursor)) {
      streak++;
      cursor = _shiftDays(cursor, -1);
    }
    return streak;
  }

  List<bool> lastSevenDays([DateTime? today]) {
    final end = today ?? DateTime.now();
    return List<bool>.generate(
      7,
      (index) => isDoneOn(_shiftDays(end, index - 6)),
    );
  }
}
