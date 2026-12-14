import 'package:flutter/foundation.dart';

import '../models/category.dart';
import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? seed})
      : _expenses = <Expense>[...?seed] {
    if (_expenses.isEmpty) {
      _expenses.addAll(_sampleExpenses());
    }
    _sort();
  }

  final List<Expense> _expenses;
  ExpenseCategory? _filter;
  int _nextId = 0;

  List<Expense> get expenses {
    final List<Expense> list = _filter == null
        ? <Expense>[..._expenses]
        : _expenses.where((Expense e) => e.category == _filter).toList();
    list.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return list;
  }

  ExpenseCategory? get filter => _filter;

  int get totalCents =>
      _expenses.fold<int>(0, (int sum, Expense e) => sum + e.amountCents);

  int get filteredTotalCents =>
      expenses.fold<int>(0, (int sum, Expense e) => sum + e.amountCents);

  Map<ExpenseCategory, int> get totalsByCategory {
    final Map<ExpenseCategory, int> totals = <ExpenseCategory, int>{};
    for (final Expense expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amountCents;
    }
    return totals;
  }

  void setFilter(ExpenseCategory? category) {
    if (_filter == category) {
      return;
    }
    _filter = category;
    notifyListeners();
  }

  void add({
    required String title,
    required int amountCents,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: 'expense-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        title: title,
        amountCents: amountCents,
        category: category,
        date: date,
      ),
    );
    _sort();
    notifyListeners();
  }

  Expense? remove(String id) {
    final int index = _expenses.indexWhere((Expense e) => e.id == id);
    if (index == -1) {
      return null;
    }
    final Expense removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(Expense expense) {
    _expenses.add(expense);
    _sort();
    notifyListeners();
  }

  void _sort() {
    _expenses.sort((Expense a, Expense b) => b.date.compareTo(a.date));
  }

  static List<Expense> _sampleExpenses() {
    final DateTime now = DateTime.now();
    return <Expense>[
      Expense(
        id: 'seed-1',
        title: 'Coffee & croissant',
        amountCents: 650,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 3)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Monthly bus pass',
        amountCents: 4200,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Groceries',
        amountCents: 5835,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-4',
        title: 'Internet bill',
        amountCents: 3999,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'seed-5',
        title: 'Running shoes',
        amountCents: 8900,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 6)),
      ),
    ];
  }
}
