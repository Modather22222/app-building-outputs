import 'package:flutter/material.dart';

/// Categories an expense can belong to.
enum ExpenseCategory {
  food(Icons.restaurant, 'Food'),
  transport(Icons.directions_car, 'Transport'),
  shopping(Icons.shopping_bag, 'Shopping'),
  bills(Icons.receipt_long, 'Bills'),
  other(Icons.category, 'Other');

  const ExpenseCategory(this.icon, this.label);

  final IconData icon;
  final String label;
}
