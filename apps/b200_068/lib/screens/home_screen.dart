import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../state/expense_store.dart';
import '../utils/format.dart';
import 'add_expense_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final List<Expense> expenses = store.expenses;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Expense Tracker'),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${expenses.length} shown',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => showAddExpenseSheet(context, store),
            icon: const Icon(Icons.add),
            label: const Text('Add expense'),
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _SummaryCard(store: store),
                ),
                _FilterBar(store: store),
                Expanded(
                  child: expenses.isEmpty
                      ? _EmptyState(filter: store.filter)
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          itemCount: expenses.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Expense expense = expenses[index];
                            return _ExpenseTile(
                              expense: expense,
                              store: store,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String label = store.filter == null
        ? 'Total spent'
        : '${store.filter!.label} total';
    final int total =
        store.filter == null ? store.totalCents : store.filteredTotalCents;
    final Map<ExpenseCategory, int> totals = store.totalsByCategory;
    final List<ExpenseCategory> top = totals.keys.toList()
      ..sort((ExpenseCategory a, ExpenseCategory b) =>
          totals[b]!.compareTo(totals[a]!));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            formatMoney(total),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: top.take(3).map((ExpenseCategory category) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(category.icon, size: 14, color: category.color),
                    const SizedBox(width: 6),
                    Text(
                      '${category.label} ${formatMoney(totals[category] ?? 0)}',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: store.filter == null,
              onSelected: (_) => store.setFilter(null),
            ),
          ),
          ...ExpenseCategory.values.map((ExpenseCategory category) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(category.icon, size: 16),
                label: Text(category.label),
                selected: store.filter == category,
                onSelected: (_) => store.setFilter(
                  store.filter == category ? null : category,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense, required this.store});

  final Expense expense;
  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey<String>(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.only(right: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      onDismissed: (_) {
        final Expense? removed = store.remove(expense.id);
        final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed "${expense.title}"'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () {
                  if (removed != null) {
                    store.restore(removed);
                  }
                },
              ),
            ),
          );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: CircleAvatar(
            backgroundColor: expense.category.color.withValues(alpha: 0.18),
            child: Icon(expense.category.icon, color: expense.category.color),
          ),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${expense.category.label} · ${formatExpenseDate(expense.date)}',
          ),
          trailing: Text(
            formatMoney(expense.amountCents),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filter});

  final ExpenseCategory? filter;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: colors.outline,
            ),
            const SizedBox(height: 16),
            Text(
              filter == null
                  ? 'No expenses yet'
                  : 'No ${filter!.label.toLowerCase()} expenses',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add expense" to record your first one.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
