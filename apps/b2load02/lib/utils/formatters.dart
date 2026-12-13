/// Formats an amount as a currency string, e.g. `42.50` -> `$42.50`.
String formatAmount(double amount) {
  final fixed = amount.abs().toStringAsFixed(2);
  final sign = amount < 0 ? '-' : '';
  return '$sign\$$fixed';
}

/// Formats a date as `yyyy-MM-dd`.
String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
