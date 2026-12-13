import 'package:flutter/material.dart';

enum Category {
  food(Icons.lunch_dining, 'Food'),
  transport(Icons.directions_bus, 'Transport'),
  shopping(Icons.shopping_bag_outlined, 'Shopping'),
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

String money(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
