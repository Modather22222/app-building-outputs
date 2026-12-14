import 'package:flutter/material.dart';

import '../models/expense_category.dart';
import '../state/expense_store.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _chip(
            context,
            label: 'All',
            icon: Icons.apps,
            selected: store.filter == null,
            onSelected: () => store.setFilter(null),
          ),
          for (final category in ExpenseCategory.values)
            _chip(
              context,
              label: category.label,
              icon: category.icon,
              selected: store.filter == category,
              onSelected: () => store.setFilter(category),
            ),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
