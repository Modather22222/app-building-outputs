import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/expense.dart';
import '../state/expense_scope.dart';
import '../state/expense_store.dart';
import '../utils/formatters.dart';
import '../widgets/add_expense_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _confirmClear(
    BuildContext context,
    ExpenseStore store,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Clear all expenses?'),
        content: const Text(
          'This removes every expense recorded in this session.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      store.clearAll();
    }
  }

  void _openAddSheet(BuildContext context, ExpenseStore store) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => AddExpenseSheet(store: store),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ExpenseStore store = ExpenseScope.of(context);
    final List<Expense> visible = store.visibleExpenses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Clear all',
            onPressed:
                store.count == 0 ? null : () => _confirmClear(context, store),
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: <Widget>[
          _SummaryCard(store: store),
          const SizedBox(height: 16),
          if (store.count > 0) ...<Widget>[
            _CategoryBreakdown(store: store),
            const SizedBox(height: 16),
          ],
          _FilterBar(store: store),
          const SizedBox(height: 8),
          if (visible.isEmpty)
            _EmptyState(filtered: store.filterCategoryId != null)
          else
            ..._buildGroups(context, store, visible),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddSheet(context, store),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
    );
  }

  List<Widget> _buildGroups(
    BuildContext context,
    ExpenseStore store,
    List<Expense> visible,
  ) {
    final List<Widget> widgets = <Widget>[];
    String? lastLabel;
    for (final Expense expense in visible) {
      final String label = formatGroupLabel(expense.date);
      if (label != lastLabel) {
        widgets.add(_GroupHeader(label: label));
        lastLabel = label;
      }
      widgets.add(_ExpenseTile(expense: expense, store: store));
    }
    return widgets;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String? filterId = store.filterCategoryId;
    final AppCategory? category =
        filterId == null ? null : categoryById(filterId);
    final int visibleCount = store.visibleExpenses.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            scheme.primaryContainer,
            scheme.secondaryContainer,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                category?.icon ?? Icons.account_balance_wallet_outlined,
                color: scheme.onPrimaryContainer,
              ),
              const SizedBox(width: 8),
              Text(
                category == null
                    ? 'Total spending'
                    : '${category.label} spending',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            formatMoney(store.visibleTotal),
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$visibleCount ${visibleCount == 1 ? 'expense' : 'expenses'}'
            '  •  ${formatMoney(store.grandTotal)} recorded overall',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final List<AppCategory> used = appCategories
        .where((AppCategory category) =>
            store.totalForCategory(category.id) > 0)
        .toList();
    if (used.isEmpty) {
      return const SizedBox.shrink();
    }

    double maxTotal = 0;
    for (final AppCategory category in used) {
      final double total = store.totalForCategory(category.id);
      if (total > maxTotal) {
        maxTotal = total;
      }
    }

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.donut_small_outlined, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text('By category', style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            for (final AppCategory category in used) ...<Widget>[
              _CategoryBar(
                category: category,
                total: store.totalForCategory(category.id),
                maxTotal: maxTotal,
                onTap: () => store.setFilter(
                  store.filterCategoryId == category.id ? null : category.id,
                ),
              ),
              if (category != used.last) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.category,
    required this.total,
    required this.maxTotal,
    required this.onTap,
  });

  final AppCategory category;
  final double total;
  final double maxTotal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: <Widget>[
            CircleAvatar(
              radius: 14,
              backgroundColor: category.color.withValues(alpha: 0.15),
              child: Icon(category.icon, size: 16, color: category.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          category.label,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      Text(
                        formatMoney(total),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: maxTotal == 0 ? 0 : total / maxTotal,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(category.color),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: store.filterCategoryId == null,
              onSelected: (_) => store.setFilter(null),
            ),
          ),
          for (final AppCategory category in appCategories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(category.icon, size: 18),
                label: Text(category.label),
                selected: store.filterCategoryId == category.id,
                onSelected: (bool selected) =>
                    store.setFilter(selected ? category.id : null),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final AppCategory category = categoryById(expense.categoryId);

    return Dismissible(
      key: ValueKey<String>(expense.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 8),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) {
        store.removeExpense(expense.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed "${expense.title}"'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => store.addExisting(expense),
              ),
            ),
          );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: category.color.withValues(alpha: 0.15),
            child: Icon(category.icon, color: category.color),
          ),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${category.label}  •  ${formatTime(expense.date)}',
          ),
          trailing: Text(
            formatMoney(expense.amount),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: <Widget>[
          Icon(Icons.receipt_long_outlined, size: 64, color: scheme.outline),
          const SizedBox(height: 12),
          Text(
            filtered ? 'No expenses in this category' : 'No expenses yet',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            filtered
                ? 'Try another category or add a new expense.'
                : 'Tap "Add expense" to record your first one.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
