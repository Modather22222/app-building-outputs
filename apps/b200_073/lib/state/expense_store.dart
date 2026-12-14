import 'package:flutter/foundation.dart';

import '../models/expense.dart';

/// In-memory store for expenses with filtering and category aggregation.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? initial})
      : _expenses = List<Expense>.of(initial ?? const <Expense>[]);

  /// A few sample entries so the first launch is not empty.
  factory ExpenseStore.seeded() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return ExpenseStore(
      initial: <Expense>[
        Expense(
          id: 'seed-1',
          title: 'Weekly groceries',
          amount: 62.40,
          categoryId: 'food',
          date: today.add(const Duration(hours: 9, minutes: 30)),
        ),
        Expense(
          id: 'seed-2',
          title: 'Morning coffee',
          amount: 4.75,
          categoryId: 'food',
          date: today.add(const Duration(hours: 8, minutes: 10)),
        ),
        Expense(
          id: 'seed-3',
          title: 'Monthly bus pass',
          amount: 48.00,
          categoryId: 'transport',
          date: today
              .subtract(const Duration(days: 1))
              .add(const Duration(hours: 18)),
        ),
        Expense(
          id: 'seed-4',
          title: 'Movie tickets',
          amount: 24.00,
          categoryId: 'entertainment',
          date: today
              .subtract(const Duration(days: 3))
              .add(const Duration(hours: 20)),
        ),
        Expense(
          id: 'seed-5',
          title: 'Electricity bill',
          amount: 86.20,
          categoryId: 'bills',
          date: today
              .subtract(const Duration(days: 5))
              .add(const Duration(hours: 11)),
        ),
      ],
    );
  }

  final List<Expense> _expenses;
  String? _filterCategoryId;
  int _idCounter = 0;

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  String? get filterCategoryId => _filterCategoryId;

  int get count => _expenses.length;

  /// Expenses matching the active filter, newest first.
  List<Expense> get visibleExpenses {
    final String? filter = _filterCategoryId;
    final List<Expense> list = filter == null
        ? List<Expense>.of(_expenses)
        : _expenses
            .where((Expense expense) => expense.categoryId == filter)
            .toList();
    list.sort((Expense a, Expense b) => b.date.compareTo(a.date));
    return list;
  }

  double get visibleTotal =>
      visibleExpenses.fold(0.0, (double sum, Expense e) => sum + e.amount);

  double get grandTotal =>
      _expenses.fold(0.0, (double sum, Expense e) => sum + e.amount);

  double totalForCategory(String categoryId) => _expenses
      .where((Expense e) => e.categoryId == categoryId)
      .fold(0.0, (double sum, Expense e) => sum + e.amount);

  void setFilter(String? categoryId) {
    if (_filterCategoryId == categoryId) {
      return;
    }
    _filterCategoryId = categoryId;
    notifyListeners();
  }

  void addExpense({
    required String title,
    required double amount,
    required String categoryId,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: 'expense-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}',
        title: title,
        amount: amount,
        categoryId: categoryId,
        date: date,
      ),
    );
    notifyListeners();
  }

  /// Re-inserts an existing expense, used by the undo action.
  void addExisting(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(String id) {
    final int before = _expenses.length;
    _expenses.removeWhere((Expense expense) => expense.id == id);
    if (_expenses.length != before) {
      notifyListeners();
    }
  }

  void clearAll() {
    if (_expenses.isEmpty) {
      return;
    }
    _expenses.clear();
    _filterCategoryId = null;
    notifyListeners();
  }
}
