import '../models/habit.dart';

const List<String> _weekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

int calendarDayDifference(DateTime a, DateTime b) {
  final start = DateTime.utc(a.year, a.month, a.day);
  final end = DateTime.utc(b.year, b.month, b.day);
  return end.difference(start).inDays;
}

String friendlyDate(DateTime date, DateTime today) {
  final normalized = Habit.dateOnly(date);
  final delta = calendarDayDifference(normalized, today);
  final label = normalized.year == today.year
      ? '${_months[normalized.month - 1]} ${normalized.day}'
      : '${_months[normalized.month - 1]} ${normalized.day}, ${normalized.year}';
  if (delta == 0) {
    return 'Today · $label';
  }
  if (delta == 1) {
    return 'Yesterday · $label';
  }
  return '${_weekdays[normalized.weekday - 1]}, $label';
}

String weekdayInitial(DateTime date) {
  return _weekdays[date.weekday - 1].substring(0, 1);
}
