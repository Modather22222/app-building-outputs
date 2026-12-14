import 'category.dart';

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amountCents,
    required this.category,
    required this.date,
  });

  final String id;
  final String title;
  final int amountCents;
  final ExpenseCategory category;
  final DateTime date;
}
