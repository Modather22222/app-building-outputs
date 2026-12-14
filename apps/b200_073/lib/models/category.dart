import 'package:flutter/material.dart';

/// A spending category with a label, icon and accent color.
class AppCategory {
  const AppCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

const List<AppCategory> appCategories = <AppCategory>[
  AppCategory(
    id: 'food',
    label: 'Food',
    icon: Icons.restaurant,
    color: Color(0xFFEF6C00),
  ),
  AppCategory(
    id: 'transport',
    label: 'Transport',
    icon: Icons.directions_bus,
    color: Color(0xFF1565C0),
  ),
  AppCategory(
    id: 'shopping',
    label: 'Shopping',
    icon: Icons.shopping_bag,
    color: Color(0xFFAD1457),
  ),
  AppCategory(
    id: 'bills',
    label: 'Bills',
    icon: Icons.receipt_long,
    color: Color(0xFF6A1B9A),
  ),
  AppCategory(
    id: 'entertainment',
    label: 'Entertainment',
    icon: Icons.movie,
    color: Color(0xFF00838F),
  ),
  AppCategory(
    id: 'health',
    label: 'Health',
    icon: Icons.favorite,
    color: Color(0xFFC62828),
  ),
  AppCategory(
    id: 'other',
    label: 'Other',
    icon: Icons.category,
    color: Color(0xFF4E342E),
  ),
];

AppCategory categoryById(String id) => appCategories.firstWhere(
      (AppCategory category) => category.id == id,
      orElse: () => appCategories.last,
    );
