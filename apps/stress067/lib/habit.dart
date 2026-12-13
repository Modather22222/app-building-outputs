/// Returns a stable `yyyy-MM-dd` key for a [date], used to record completions.
String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Human readable label for today, e.g. "Saturday, December 13, 2026".
String todayLabel() {
  final now = DateTime.now();
  final weekday = _weekdayNames[now.weekday - 1];
  final month = _monthNames[now.month - 1];
  return '$weekday, $month ${now.day}, ${now.year}';
}

const List<String> weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

/// A single habit the user wants to repeat daily.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  final String name;
  final String emoji;

  /// Days the habit was completed, as [dayKey] strings.
  final Set<String> completions;

  bool isDoneOn(String key) => completions.contains(key);

  bool get isDoneToday => isDoneOn(dayKey(DateTime.now()));

  /// Consecutive days completed, ending today (or yesterday if today is
  /// still unchecked).
  int get currentStreak {
    var day = DateTime.now();
    day = DateTime(day.year, day.month, day.day);
    if (!isDoneOn(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(dayKey(day))) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
