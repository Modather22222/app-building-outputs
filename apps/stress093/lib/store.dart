import 'package:flutter/foundation.dart' hide Category;

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.70,
        category: Category.food,
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 25,
        category: Category.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Cinema tickets',
        amount: 18.50,
        category: Category.fun,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Electricity bill',
        amount: 63.20,
        category: Category.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

  double get total => _expenses.fold(0.0, (sum, e) => sum + e.amount);

  Map<Category, double> get totalsByCategory {
    final totals = <Category, double>{};
    for (final category in Category.values) {
      final t = _expenses
          .where((e) => e.category == category)
          .fold(0.0, (sum, e) => sum + e.amount);
      if (t > 0) totals[category] = t;
    }
    return totals;
  }

  void addExpense({
    required String title,
    required double amount,
    required Category category,
  }) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim().isEmpty ? 'Expense' : title.trim(),
      amount: amount,
      category: category,
      date: DateTime.now(),
    ));
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
