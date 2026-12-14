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

String formatMoney(int cents) {
  final bool negative = cents < 0;
  final int abs = cents.abs();
  final String whole = _groupThousands((abs ~/ 100).toString());
  final String fraction = (abs % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}\$$whole.$fraction';
}

String formatExpenseDate(DateTime date) {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime day = DateTime(date.year, date.month, date.day);
  final int diff = today.difference(day).inDays;
  if (diff == 0) {
    return 'Today';
  }
  if (diff == 1) {
    return 'Yesterday';
  }
  final String month = _months[date.month - 1];
  if (date.year != now.year) {
    return '$month ${date.day}, ${date.year}';
  }
  return '$month ${date.day}';
}

String _groupThousands(String digits) {
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
