import 'package:flutter/foundation.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Coffee',
        amount: 4.5,
        category: 'Food',
        date: now,
      ),
      Expense(
        id: 'seed-2',
        title: 'Groceries',
        amount: 54.2,
        category: 'Food',
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Metro card',
        amount: 20,
        category: 'Transport',
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Cinema ticket',
        amount: 12.5,
        category: 'Fun',
        date: now.subtract(const Duration(days: 3)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];

  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

  double get total =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  double totalFor(String category) => _expenses
      .where((expense) => expense.category == category)
      .fold(0, (sum, expense) => sum + expense.amount);

  void addExpense({
    required String title,
    required double amount,
    required String category,
  }) {
    _expenses.add(Expense(
      id: 'e-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      amount: amount,
      category: category,
      date: DateTime.now(),
    ));
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
