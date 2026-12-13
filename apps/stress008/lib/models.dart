import 'package:flutter/material.dart';

@immutable
class ExpenseCategory {
  const ExpenseCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

const List<ExpenseCategory> kCategories = [
  ExpenseCategory('Food', Icons.restaurant),
  ExpenseCategory('Transport', Icons.directions_bus),
  ExpenseCategory('Shopping', Icons.shopping_bag),
  ExpenseCategory('Bills', Icons.receipt_long),
  ExpenseCategory('Fun', Icons.movie),
  ExpenseCategory('Other', Icons.category),
];

@immutable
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
  final String category;
  final DateTime date;
}

const List<String> kMonthAbbreviations = [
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

String formatAmount(double amount) => '\$${amount.toStringAsFixed(2)}';

String formatDate(DateTime date) =>
    '${kMonthAbbreviations[date.month - 1]} ${date.day}';
