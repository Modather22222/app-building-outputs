import 'package:flutter/material.dart';

import 'habit.dart';
import 'habit_store.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress007'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add habit',
        onPressed: () => _showAddHabitSheet(context),
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final habits = store.habits;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ProgressCard(store: store),
              const SizedBox(height: 16),
              if (habits.isEmpty)
                const _EmptyState()
              else ...[
                Text('Today\u2019s checklist',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  'Tap to check off \u2022 long-press to delete',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
                const SizedBox(height: 8),
                for (final habit in habits)
                  _HabitCard(habit: habit, store: store),
              ],
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showAddHabitSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddHabitSheet(store: store),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final today = DateTime.parse(store.todayKey);
    final dateLine =
        '${_weekdays[today.weekday - 1]}, ${_months[today.month - 1]} ${today.day}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dateLine,
                style: textTheme.labelLarge
                    ?.copyWith(color: scheme.primary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(
              '${store.doneToday} of ${store.habits.length} completed',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: store.progressToday,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            if (store.allDoneToday) ...[
              const SizedBox(height: 8),
              Text('All done for today \u2014 nice work! \uD83C\uDF89',
                  style: textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.habit, required this.store});

  final Habit habit;
  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final done = habit.isDoneOn(store.todayKey);
    final streak = habit.currentStreak(store.todayKey);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => store.toggle(habit),
        onLongPress: () => _confirmDelete(context),
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          child: Text(habit.emoji),
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            decoration: done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Row(
          children: [
            Flexible(
              child: Text(
                streak > 0 ? '\uD83D\uDD25 $streak-day streak' : 'No streak yet',
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ),
            const SizedBox(width: 8),
            _WeekDots(habit: habit, todayKey: store.todayKey),
          ],
        ),
        trailing: Checkbox(
          value: done,
          onChanged: (_) => store.toggle(habit),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${habit.name}" and its history will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ).then((confirmed) {
      if (confirmed == true) {
        store.removeHabit(habit.id);
      }
    });
  }
}

class _WeekDots extends StatelessWidget {
  const _WeekDots({required this.habit, required this.todayKey});

  final Habit habit;
  final String todayKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = DateTime.parse(todayKey);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (index) {
        final date = today.subtract(Duration(days: 6 - index));
        final done = habit.isDoneOn(dayKey(date));
        return Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(left: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? scheme.primary : Colors.transparent,
            border: Border.all(
              color: done ? scheme.primary : scheme.outlineVariant,
              width: index == 6 ? 2 : 1,
            ),
          ),
        );
      }),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: 240,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.checklist_rounded, size: 48, color: scheme.outline),
            const SizedBox(height: 12),
            Text('No habits yet', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Tap + to add your first habit.',
                style: textTheme.bodySmall?.copyWith(color: scheme.outline)),
          ],
        ),
      ),
    );
  }
}

class _AddHabitSheet extends StatefulWidget {
  const _AddHabitSheet({required this.store});

  final HabitStore store;

  @override
  State<_AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<_AddHabitSheet> {
  final _controller = TextEditingController();
  var _emoji = '\u2705';

  static const _emojiChoices = [
    '\u2705',
    '\uD83E\uDDD8',
    '\uD83D\uDCA7',
    '\uD83D\uDCD6',
    '\uD83D\uDEB6',
    '\uD83D\uDCAA',
    '\uD83D\uDECC',
    '\uD83E\uDD57',
    '\u2600\uFE0F',
    '\uD83C\uDF19',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    widget.store.addHabit(name, _emoji);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('New habit', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Habit name',
              hintText: 'e.g. Meditate 5 minutes',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final emoji in _emojiChoices)
                ChoiceChip(
                  label: Text(emoji),
                  selected: _emoji == emoji,
                  onSelected: (_) => setState(() => _emoji = emoji),
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _submit, child: const Text('Add habit')),
        ],
      ),
    );
  }
}
