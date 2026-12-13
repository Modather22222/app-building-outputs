import 'package:flutter/material.dart';

import '../models/expense_category.dart';
import '../state/expense_store.dart';
import '../utils/formatters.dart';
import 'add_expense_sheet.dart';

/// Main screen: totals summary plus the scrollable list of expenses.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseStore _store = ExpenseStore();

  void _openAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddExpenseSheet(onAdd: _store.addExpense),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Load test b2load02'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final expenses = _store.expenses;
          final totals = _store.totalsByCategory;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total spent',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatAmount(_store.grandTotal),
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final category in ExpenseCategory.values)
                            _CategoryChip(
                              category: category,
                              total: totals[category] ?? 0,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: expenses.isEmpty
                    ? const Center(
                        child: Text(
                          'No expenses yet.\nTap "Add expense" to get started.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final expense = expenses[index];
                          return Dismissible(
                            key: ValueKey(expense.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Theme.of(context)
                                  .colorScheme
                                  .errorContainer,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              child: Icon(
                                Icons.delete,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onErrorContainer,
                              ),
                            ),
                            onDismissed: (_) =>
                                _store.removeExpense(expense.id),
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Icon(expense.category.icon),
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
                                style:
                                    Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.total});

  final ExpenseCategory category;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(category.icon, size: 18),
      label: Text('${category.label}: ${formatAmount(total)}'),
      visualDensity: VisualDensity.compact,
    );
  }
}
