import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore.seeded() {
    final DateTime now = DateTime.now();
    _expenses.addAll(<Expense>[
      Expense(
        id: 'seed-1',
        title: 'Weekly groceries',
        amount: 42.75,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 25.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Internet bill',
        amount: 39.99,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Running shoes',
        amount: 89.00,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 5)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Movie night',
        amount: 18.00,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 6)),
      ),
    ]);
  }

  final List<Expense> _expenses = <Expense>[];
  ExpenseCategory? _categoryFilter;

  ExpenseCategory? get categoryFilter => _categoryFilter;

  bool get hasAnyExpenses => _expenses.isNotEmpty;

  List<Expense> get expenses {
    final List<Expense> visible = _categoryFilter == null
        ? List<Expense>.of(_expenses)
        : _expenses
            .where((Expense expense) => expense.category == _categoryFilter)
            .toList();
    visible.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return List<Expense>.unmodifiable(visible);
  }

  double get total =>
      expenses.fold(0, (double sum, Expense expense) => sum + expense.amount);

  double get average =>
      expenses.isEmpty ? 0 : total / expenses.length;

  void setFilter(ExpenseCategory? category) {
    if (_categoryFilter == category) {
      return;
    }
    _categoryFilter = category;
    notifyListeners();
  }

  void add(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  int remove(Expense expense) {
    final int index = _expenses.indexOf(expense);
    if (index < 0) {
      return -1;
    }
    _expenses.removeAt(index);
    notifyListeners();
    return index;
  }

  void restore(Expense expense, int index) {
    _expenses.insert(index.clamp(0, _expenses.length), expense);
    notifyListeners();
  }

  void clear() {
    if (_expenses.isEmpty) {
      return;
    }
    _expenses.clear();
    notifyListeners();
  }
}
