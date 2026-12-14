import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];
  int _nextId = 0;

  List<Expense> get expenses {
    final sorted = List<Expense>.of(_expenses);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get total =>
      _expenses.fold<double>(0, (sum, expense) => sum + expense.amount);

  double get thisMonthTotal {
    final now = DateTime.now();
    return _expenses
        .where(
          (expense) =>
              expense.date.year == now.year && expense.date.month == now.month,
        )
        .fold<double>(0, (sum, expense) => sum + expense.amount);
  }

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{
      for (final category in ExpenseCategory.values) category: 0,
    };
    for (final expense in _expenses) {
      totals[expense.category] = totals[expense.category]! + expense.amount;
    }
    return totals;
  }

  List<Expense> byCategory(ExpenseCategory? category) {
    if (category == null) {
      return expenses;
    }
    return expenses.where((expense) => expense.category == category).toList();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: 'expense_${_nextId++}',
        title: title,
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    final samples =
        <
          ({String title, double amount, ExpenseCategory category, int daysAgo})
        >[
          (
            title: 'Coffee & bagel',
            amount: 9.40,
            category: ExpenseCategory.food,
            daysAgo: 0,
          ),
          (
            title: 'Monthly bus pass',
            amount: 42.00,
            category: ExpenseCategory.transport,
            daysAgo: 2,
          ),
          (
            title: 'Groceries',
            amount: 76.85,
            category: ExpenseCategory.food,
            daysAgo: 3,
          ),
          (
            title: 'Running shoes',
            amount: 89.99,
            category: ExpenseCategory.shopping,
            daysAgo: 5,
          ),
          (
            title: 'Electricity bill',
            amount: 64.20,
            category: ExpenseCategory.bills,
            daysAgo: 8,
          ),
          (
            title: 'Cinema tickets',
            amount: 24.00,
            category: ExpenseCategory.entertainment,
            daysAgo: 11,
          ),
          (
            title: 'Pharmacy',
            amount: 18.35,
            category: ExpenseCategory.health,
            daysAgo: 14,
          ),
        ];
    for (final sample in samples) {
      _expenses.add(
        Expense(
          id: 'expense_${_nextId++}',
          title: sample.title,
          amount: sample.amount,
          category: sample.category,
          date: now.subtract(Duration(days: sample.daysAgo)),
        ),
      );
    }
  }
}
