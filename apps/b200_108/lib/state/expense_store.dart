import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = [];
  ExpenseCategory? _filter;

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses {
    final result = _filter == null
        ? List<Expense>.from(_expenses)
        : _expenses.where((expense) => expense.category == _filter).toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  int get visibleCount => expenses.length;

  double get visibleTotal =>
      expenses.fold(0, (sum, expense) => sum + expense.amount);

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    final trimmed = title.trim();
    _expenses.add(
      Expense(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: trimmed.isEmpty ? 'Untitled expense' : trimmed,
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  void deleteExpense(String id) {
    final removed = _expenses.length;
    _expenses.removeWhere((expense) => expense.id == id);
    if (_expenses.length != removed) {
      notifyListeners();
    }
  }

  void _seed() {
    final today = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Coffee at Blue Bottle',
        amount: 4.50,
        category: ExpenseCategory.food,
        date: today,
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus ticket',
        amount: 2.75,
        category: ExpenseCategory.transport,
        date: today,
      ),
      Expense(
        id: 'seed-3',
        title: 'Groceries',
        amount: 38.20,
        category: ExpenseCategory.food,
        date: today.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Movie night',
        amount: 15.00,
        category: ExpenseCategory.entertainment,
        date: today.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Electricity bill',
        amount: 62.40,
        category: ExpenseCategory.bills,
        date: today.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-6',
        title: 'New sneakers',
        amount: 79.99,
        category: ExpenseCategory.shopping,
        date: today.subtract(const Duration(days: 5)),
      ),
    ]);
  }
}
