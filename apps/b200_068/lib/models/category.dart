import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('Food', Icons.restaurant, Color(0xFFE8734A)),
  transport('Transport', Icons.directions_bus, Color(0xFF4A90E2)),
  shopping('Shopping', Icons.shopping_bag, Color(0xFF9B59B6)),
  bills('Bills', Icons.receipt_long, Color(0xFF16A085)),
  fun('Fun', Icons.celebration, Color(0xFFF1C40F)),
  other('Other', Icons.category, Color(0xFF7F8C8D));

  const ExpenseCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
