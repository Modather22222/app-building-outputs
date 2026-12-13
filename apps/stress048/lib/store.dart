import 'package:flutter/foundation.dart' hide Category;

import 'models.dart';

/// In-memory expense list with change notification so the UI can react to
/// additions and removals without any external state package.
class ExpenseStore extends ChangeNotifier {
  ExpenseStore({List<Expense>? seed}) : _expenses = List.of(seed ?? _samples);

  final List<Expense> _expenses;

  static final List<Expense> _samples = [
    Expense(
      id: 'e1',
      title: 'Groceries',
      amount: 42.80,
      category: Category.food,
      date: DateTime.now(),
    ),
    Expense(
      id: 'e2',
      title: 'Bus pass',
      amount: 25.00,
      category: Category.transport,
      date: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Expense(
      id: 'e3',
      title: 'Cinema tickets',
      amount: 18.50,
      category: Category.entertainment,
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Expense(
      id: 'e4',
      title: 'Electricity bill',
      amount: 63.20,
      category: Category.bills,
      date: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Expense(
      id: 'e5',
      title: 'Running shoes',
      amount: 54.99,
      category: Category.shopping,
      date: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  /// All expenses, newest first.
  List<Expense> get expenses {
    final sorted = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  double get totalSpent =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  double spentOn(Category category) => _expenses
      .where((expense) => expense.category == category)
      .fold(0.0, (sum, expense) => sum + expense.amount);

  void addExpense({
    required String title,
    required double amount,
    required Category category,
    DateTime? date,
  }) {
    _expenses.add(Expense(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      category: category,
      date: date ?? DateTime.now(),
    ));
    notifyListeners();
  }

  void insert(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();
  }
}
