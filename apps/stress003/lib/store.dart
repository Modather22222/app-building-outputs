import 'package:flutter/foundation.dart';

import 'models.dart';

class ExpenseStore extends ChangeNotifier {
  ExpenseStore() {
    final now = DateTime.now();
    _expenses.addAll([
      Expense(
        id: 'seed-1',
        title: 'Groceries',
        amount: 42.80,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'seed-2',
        title: 'Bus pass',
        amount: 25.00,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'seed-3',
        title: 'Power bill',
        amount: 63.15,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 4)),
      ),
    ]);
  }

  final List<Expense> _expenses = [];
  ExpenseCategory? _filter;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  ExpenseCategory? get filter => _filter;

  List<Expense> get expenses {
    final list = (_filter == null
            ? List<Expense>.of(_expenses)
            : _expenses.where((e) => e.category == _filter).toList())
        ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get total =>
      _expenses.fold(0, (sum, e) => sum + e.amount);

  Map<ExpenseCategory, double> get totalsByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final e in _expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  void setFilter(ExpenseCategory? category) {
    _filter = category;
    notifyListeners();
  }

  void add(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void remove(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  static String formatDate(DateTime d) =>
      '${_months[d.month - 1]} ${d.day}, ${d.year}';

  static String money(double v) => '\$${v.toStringAsFixed(2)}';
}
