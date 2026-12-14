const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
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

const List<String> _weekdayLetters = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime shiftDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

String formatFullDate(DateTime date) {
  final String weekday = _weekdayNames[date.weekday - 1];
  final String month = _monthNames[date.month - 1];
  return '$weekday, $month ${date.day}';
}

String weekdayLetter(DateTime date) => _weekdayLetters[date.weekday - 1];

String dayCountLabel(int count) => count == 1 ? '1 day' : '$count days';
