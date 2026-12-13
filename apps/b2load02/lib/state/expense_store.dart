import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

/// In-memory store of expenses, exposed to the UI as a [ChangeNotifier].
class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.50,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 12.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Coffee beans',
        amount: 8.75,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 3)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  /// Newest first.
  List<Expense> get expenses {
    final copy = List<Expense>.of(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(copy);
  }

  double get grandTotal =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
