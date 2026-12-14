import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFEF6C00)),
  transport('Transport', Icons.directions_bus, Color(0xFF1565C0)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF6A1B9A)),
  bills('Bills', Icons.receipt_long, Color(0xFFC62828)),
  entertainment('Entertainment', Icons.movie, Color(0xFF00838F)),
  health('Health', Icons.medical_services, Color(0xFF2E7D32)),
  other('Other', Icons.category, Color(0xFF546E7A));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
