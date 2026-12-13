import 'package:flutter/material.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = [];

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Coffee',
        amount: 4.5,
        category: Category.food,
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 32,
        category: Category.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Running shoes',
        amount: 89.99,
        category: Category.shopping,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 60,
        category: Category.bills,
        date: now.subtract(const Duration(days: 5)),
      ),
    ]);
  }

  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get total => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  Map<Category, double> get totalsByCategory {
    final totals = {for (final c in Category.values) c: 0.0};
    for (final e in _expenses) {
      totals[e.category] = totals[e.category]! + e.amount;
    }
    return totals;
  }

  void add(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}

class StoreScope extends InheritedNotifier<ExpenseStore> {
  const StoreScope({
    super.key,
    required ExpenseStore store,
    required super.child,
  }) : super(notifier: store);

  static ExpenseStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
