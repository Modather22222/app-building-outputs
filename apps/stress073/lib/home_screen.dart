import 'package:flutter/material.dart';

import 'add_expense_sheet.dart';
import 'expense_store.dart';
import 'models.dart';

/// Home screen: total, per-category breakdown, and the swipe-to-delete list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ExpenseStore get _store => widget.store;

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _store.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _openAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => AddExpenseSheet(
        onSave: ({
          required title,
          required amount,
          required category,
          required date,
        }) =>
            _store.add(
              title: title,
              amount: amount,
              category: category,
              date: date,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = _store.expenses;
    final totals = _store.totalsByCategory;

    return Scaffold(
      appBar: AppBar(title: const Text('Expenses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: expenses.isEmpty
          ? const _EmptyState()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                _TotalCard(total: _store.total, count: expenses.length),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final entry in totals.entries)
                      _CategoryChip(category: entry.key, amount: entry.value),
                  ],
                ),
                const SizedBox(height: 12),
                for (final expense in expenses)
                  _ExpenseTile(
                    expense: expense,
                    onDismissed: () => _store.remove(expense.id),
                  ),
              ],
            ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.count});

  final double total;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total spent', style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              formatAmount(total),
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '$count ${count == 1 ? 'expense' : 'expenses'} tracked',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.amount});

  final ExpenseCategory category;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(category.icon, size: 18, color: category.color),
      label: Text('${category.label} · ${formatAmount(amount)}'),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.onDismissed});

  final Expense expense;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey<String>(expense.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: Colors.redAccent,
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: expense.category.color.withValues(alpha: 0.18),
            child: Icon(
              expense.category.icon,
              color: expense.category.color,
              size: 20,
            ),
          ),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${expense.category.label} · ${formatDate(expense.date)}',
          ),
          trailing: Text(
            formatAmount(expense.amount),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.savings_outlined,
              size: 64, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          const Text('No expenses yet'),
          const SizedBox(height: 4),
          const Text('Tap "Add expense" to get started.'),
        ],
      ),
    );
  }
}
