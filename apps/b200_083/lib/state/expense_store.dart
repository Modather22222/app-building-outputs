import 'package:flutter/foundation.dart';

import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    _seed();
  }

  final List<Expense> _expenses = <Expense>[];

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  double get total => totalOf(_expenses);

  double totalOf(Iterable<Expense> items) =>
      items.fold(0, (sum, expense) => sum + expense.amount);

  List<Expense> byCategory(ExpenseCategory? category) {
    if (category == null) return expenses;
    return _expenses.where((expense) => expense.category == category).toList();
  }

  void add(Expense expense) {
    _expenses.add(expense);
    _sort();
    notifyListeners();
  }

  void removeById(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }

  void _sort() {
    _expenses.sort((a, b) => b.date.compareTo(a.date));
  }

  void _seed() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.50,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Metro card top-up',
        amount: 20.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Electricity bill',
        amount: 65.20,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Movie night',
        amount: 18.00,
        category: ExpenseCategory.fun,
        date: now.subtract(const Duration(days: 4)),
      ),
    ]);
    _sort();
  }
}
