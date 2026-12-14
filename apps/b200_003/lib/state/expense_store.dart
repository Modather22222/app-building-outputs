import 'package:flutter/foundation.dart';

import '../models/category.dart';
import '../models/expense.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore();

  factory ExpenseStore.seeded() {
    final store = ExpenseStore();
    final now = DateTime.now();
    store._expenses.addAll(<Expense>[
      Expense(
        id: store._newId(),
        title: 'Groceries',
        amount: 42.75,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 4)),
      ),
      Expense(
        id: store._newId(),
        title: 'Bus pass',
        amount: 18.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1, hours: 2)),
      ),
      Expense(
        id: store._newId(),
        title: 'Cinema tickets',
        amount: 24.50,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 3)),
      ),
      Expense(
        id: store._newId(),
        title: 'Electricity bill',
        amount: 63.20,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 5)),
      ),
    ]);
    return store;
  }

  final List<Expense> _expenses = <Expense>[];
  int _nextId = 1;

  String _newId() => 'exp-${_nextId++}';

  List<Expense> get expenses => List<Expense>.unmodifiable(_expenses);

  List<Expense> get sortedExpenses =>
      List<Expense>.of(_expenses)
        ..sort((a, b) => b.date.compareTo(a.date));

  double get total =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final result = <ExpenseCategory, double>{};
    for (final expense in _expenses) {
      result.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return result;
  }

  void addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
  }) {
    _expenses.add(
      Expense(
        id: _newId(),
        title: title,
        amount: amount,
        category: category,
        date: date,
      ),
    );
    notifyListeners();
  }

  void updateExpense(Expense expense) {
    final index = _expenses.indexWhere((item) => item.id == expense.id);
    if (index == -1) {
      return;
    }
    _expenses[index] = expense;
    notifyListeners();
  }

  Expense? removeExpense(String id) {
    final index = _expenses.indexWhere((expense) => expense.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _expenses.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreExpense(Expense expense) {
    if (_expenses.any((item) => item.id == expense.id)) {
      return;
    }
    _expenses.add(expense);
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
