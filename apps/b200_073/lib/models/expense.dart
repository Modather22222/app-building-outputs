/// A single recorded expense.
class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.date,
  });

  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final DateTime date;
}
