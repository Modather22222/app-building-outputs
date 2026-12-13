import 'package:flutter/material.dart';

enum Category {
  food(Icons.restaurant, 'Food'),
  transport(Icons.directions_transit, 'Transport'),
  shopping(Icons.shopping_bag, 'Shopping'),
  bills(Icons.receipt_long, 'Bills'),
  fun(Icons.sports_esports, 'Fun'),
  other(Icons.category, 'Other');

  const Category(this.icon, this.label);

  final IconData icon;
  final String label;
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final Category category;
  final DateTime date;
}

const List<String> monthShorts = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDate(DateTime d) =>
    '${monthShorts[d.month - 1]} ${d.day}, ${d.year}';

String formatAmount(double amount) => '\$${amount.toStringAsFixed(2)}';
