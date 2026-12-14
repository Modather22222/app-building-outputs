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

String formatMoney(double amount) {
  final isNegative = amount < 0;
  final parts = amount.abs().toStringAsFixed(2).split('.');
  final whole = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(whole[i]);
  }
  return '${isNegative ? '-' : ''}\$${buffer.toString()}.${parts[1]}';
}

String formatLongDate(DateTime date) =>
    '${_months[date.month - 1]} ${date.day}, ${date.year}';

String formatRelativeDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(date.year, date.month, date.day);
  final daysAgo = today.difference(target).inDays;
  if (daysAgo == 0) {
    return 'Today';
  }
  if (daysAgo == 1) {
    return 'Yesterday';
  }
  if (daysAgo > 1 && daysAgo < 7) {
    return '$daysAgo days ago';
  }
  return formatLongDate(date);
}
