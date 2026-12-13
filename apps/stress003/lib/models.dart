import 'package:flutter/foundation.dart';

enum ExpenseCategory {
  food('Food', '🍔'),
  transport('Transport', '🚌'),
  shopping('Shopping', '🛍️'),
  bills('Bills', '🧾'),
  health('Health', '💊'),
  other('Other', '✨');

  const ExpenseCategory(this.label, this.emoji);

  final String label;
  final String emoji;
}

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
  final ExpenseCategory category;
  final DateTime date;
}
