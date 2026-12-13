import 'package:flutter/material.dart';

import 'models.dart';
import 'store.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final seed = Colors.teal;
    return MaterialApp(
      title: 'Stress stress048',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: seed)),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      ),
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseStore _store = ExpenseStore();

  Future<void> _openAddSheet() async {
    final input = await showModalBottomSheet<_ExpenseInput>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _ExpenseFormSheet(),
    );
    if (input != null) {
      _store.addExpense(
        title: input.title,
        amount: input.amount,
        category: input.category,
        date: input.date,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress048')),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddSheet,
        tooltip: 'Add expense',
        child: const Icon(Icons.add),
      ),
      body: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          final expenses = _store.expenses;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            children: [
              _SummaryCard(store: _store),
              const SizedBox(height: 8),
              if (expenses.isEmpty)
                const _EmptyState()
              else
                ...expenses.map(
                  (expense) => _ExpenseTile(store: _store, expense: expense),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final total = store.totalSpent;
    final trackColor = Theme.of(context).colorScheme.onSurface.withAlpha(30);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total spent', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(
              '\$${total.toStringAsFixed(2)}',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...Category.values.map((category) {
              final spent = store.spentOn(category);
              final share = total <= 0 ? 0.0 : spent / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(category.icon, size: 16, color: category.color),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(category.label,
                              style: Theme.of(context).textTheme.bodySmall),
                        ),
                        Text('\$${spent.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: share,
                      minHeight: 6,
                      color: category.color,
                      backgroundColor: trackColor,
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.store, required this.expense});

  final ExpenseStore store;
  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final category = expense.category;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Dismissible(
        key: ValueKey(expense.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: Theme.of(context).colorScheme.errorContainer,
          child: Icon(Icons.delete,
              color: Theme.of(context).colorScheme.onErrorContainer),
        ),
        onDismissed: (_) {
          store.removeExpense(expense.id);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('"${expense.title}" deleted'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () => store.insert(expense),
                ),
              ),
            );
        },
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: category.color.withAlpha(40),
            foregroundColor: category.color,
            child: Icon(category.icon, size: 20),
          ),
          title: Text(
            expense.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${category.label} · ${formatDate(expense.date)}',
          ),
          trailing: Text(
            '-\$${expense.amount.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.w600),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.savings_outlined,
              size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          const Text('No expenses yet'),
          Text('Tap + to add your first expense',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ExpenseInput {
  const _ExpenseInput(this.title, this.amount, this.category, this.date);

  final String title;
  final double amount;
  final Category category;
  final DateTime date;
}

class _ExpenseFormSheet extends StatefulWidget {
  const _ExpenseFormSheet();

  @override
  State<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<_ExpenseFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  Category _category = Category.other;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_ExpenseInput(
      _titleController.text.trim(),
      double.parse(_amountController.text.trim().replaceAll(',', '.')),
      _category,
      _date,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New expense',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit_note),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Enter a title'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments_outlined),
                  prefixText: '\$ ',
                ),
                validator: (value) {
                  final amount =
                      double.tryParse(value?.replaceAll(',', '.') ?? '');
                  return (amount == null || amount <= 0)
                      ? 'Enter a valid amount'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in Category.values)
                    ChoiceChip(
                      label: Text(category.label),
                      avatar: Icon(category.icon,
                          size: 18, color: category.color),
                      selected: _category == category,
                      onSelected: (_) =>
                          setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: Text(formatDate(_date)),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: const Text('Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
