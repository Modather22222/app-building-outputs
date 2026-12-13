import 'package:flutter/material.dart';

/// Spending categories supported by the tracker.
enum Category { food, transport, shopping, entertainment, bills, other }

extension CategoryInfo on Category {
  String get label => switch (this) {
        Category.food => 'Food',
        Category.transport => 'Transport',
        Category.shopping => 'Shopping',
        Category.entertainment => 'Entertainment',
        Category.bills => 'Bills',
        Category.other => 'Other',
      };

  IconData get icon => switch (this) {
        Category.food => Icons.restaurant,
        Category.transport => Icons.directions_car,
        Category.shopping => Icons.shopping_bag,
        Category.entertainment => Icons.movie,
        Category.bills => Icons.receipt_long,
        Category.other => Icons.category,
      };

  Color get color => switch (this) {
        Category.food => Colors.orange,
        Category.transport => Colors.blue,
        Category.shopping => Colors.purple,
        Category.entertainment => Colors.pink,
        Category.bills => Colors.red,
        Category.other => Colors.teal,
      };
}

/// A single tracked expense.
class Expense {
  Expense({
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
