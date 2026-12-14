import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFEF6C00)),
  transport('Transport', Icons.directions_bus, Color(0xFF1565C0)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFFAD1457)),
  bills('Bills', Icons.receipt_long, Color(0xFF6A1B9A)),
  health('Health', Icons.health_and_safety, Color(0xFF2E7D32)),
  entertainment('Entertainment', Icons.movie, Color(0xFF00838F)),
  other('Other', Icons.category, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
