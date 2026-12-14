import 'package:flutter/material.dart';

import '../state/expense_store.dart';
import '../utils/formatters.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filter = store.filter;
    final count = store.visibleCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                size: 20,
                color: scheme.onPrimaryContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  filter == null ? 'Total spent' : '${filter.label} spending',
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatMoney(store.visibleTotal),
            style: textTheme.displaySmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$count ${count == 1 ? 'expense' : 'expenses'}'
            '${filter == null ? ' tracked' : ' in this category'}',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
            ),
          ),
          if (filter != null) ...[
            const SizedBox(height: 14),
            ActionChip(
              avatar: const Icon(Icons.close, size: 18),
              label: const Text('Show all categories'),
              onPressed: () => store.setFilter(null),
            ),
          ],
        ],
      ),
    );
  }
}
