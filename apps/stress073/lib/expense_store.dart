import 'package:flutter/foundation.dart';

import 'models.dart';

/// Holds all expense state in memory and notifies listeners on every change.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final today = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 54.20,
        category: ExpenseCategory.food,
        date: today.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 25.00,
        category: ExpenseCategory.transport,
        date: today.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Movie night',
        amount: 18.50,
        category: ExpenseCategory.fun,
        date: today.subtract(const Duration(days: 4)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  /// Expenses sorted newest first.
  List<Expense> get expenses {
    final sorted = List<Expense>.of(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void add({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(Expense(
      id: 'exp-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      amount: amount,
      category: category,
      date: date,
    ));
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
