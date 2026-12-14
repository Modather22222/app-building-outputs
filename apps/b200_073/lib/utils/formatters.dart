const List<String> _monthNames = <String>[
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

/// Formats a value as US dollars with thousands separators, e.g. `$1,234.50`.
String formatMoney(double value) {
  final bool negative = value < 0;
  final String fixed = value.abs().toStringAsFixed(2);
  final List<String> parts = fixed.split('.');
  final String integer = parts[0];
  final String decimals = parts[1];
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < integer.length; i++) {
    final int remaining = integer.length - i;
    buffer.write(integer[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write(',');
    }
  }
  return '${negative ? '-' : ''}\$$buffer.$decimals';
}

/// `Sep 4, 2026` style date.
String formatDay(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';

/// `Today`, `Yesterday`, or a full date, used for list group headers.
String formatGroupLabel(DateTime date) {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = DateTime(date.year, date.month, date.day);
  final int difference = today.difference(day).inDays;
  if (difference == 0) {
    return 'Today';
  }
  if (difference == 1) {
    return 'Yesterday';
  }
  return formatDay(date);
}

/// `3:05 PM` style time.
String formatTime(DateTime date) {
  final int hour = date.hour;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String period = hour >= 12 ? 'PM' : 'AM';
  final int displayHour = hour % 12 == 0 ? 12 : hour % 12;
  return '$displayHour:$minute $period';
}
