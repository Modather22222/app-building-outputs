import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'common.dart';
import 'wallet_scope.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = WalletScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final week = controller.last7Days;
    final maxDayTotal = week.map((d) => d.total).reduce(math.max);
    final denominator = maxDayTotal <= 0 ? 1.0 : maxDayTotal;
    final weekTotal = week.fold<double>(0.0, (sum, d) => sum + d.total);

    final categories = controller.expensesByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final categoryTotal =
        categories.fold<double>(0.0, (sum, e) => sum + e.value);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Row(
          children: [
            Text(
              'Spending · last 7 days',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: weekTotal),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Text(
                formatMoney(value),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ),
          ],
        ),
        _WeekChart(week: week, denominator: denominator),
        const SizedBox(height: 26),
        Text(
          'Top categories',
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (categories.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'No expenses recorded yet.',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          )
        else
          for (final entry in categories)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _CategoryRow(
                category: entry.key,
                amount: entry.value,
                fraction:
                    categoryTotal <= 0 ? 0.0 : entry.value / categoryTotal,
              ),
            ),
      ],
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.week, required this.denominator});

  final List<({String label, double total})> week;
  final double denominator;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        height: 158,
        child: Row(
          children: [
            for (var i = 0; i < week.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _buildDay(context, week[i], i == week.length - 1),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDay(
    BuildContext context,
    ({String label, double total}) day,
    bool isToday,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final fraction = math.min(day.total / denominator, 1.0);
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(day.total),
              tween: Tween<double>(begin: 0.0, end: fraction),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => FractionallySizedBox(
                alignment: Alignment.bottomCenter,
                heightFactor: t,
                child: child,
              ),
              child: Container(
                width: 18,
                decoration: BoxDecoration(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(9)),
                  color: isToday
                      ? scheme.primary
                      : scheme.primary.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          day.label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            color: isToday ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.fraction,
  });

  final String category;
  final double amount;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      key: ValueKey(category),
      tween: Tween<double>(begin: 0.0, end: fraction),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(categoryIcon(category), size: 17, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13.5),
                ),
                const Spacer(),
                Text(
                  formatMoney(amount),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Container(
              height: 8,
              width: double.infinity,
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: t,
                  heightFactor: 1.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
