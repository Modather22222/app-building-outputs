import 'package:flutter/material.dart';

import 'habit.dart';
import 'habit_store.dart';

const List<String> _emojiChoices = [
  '💧',
  '🚶',
  '📖',
  '💪',
  '🧘',
  '🛏️',
  '🥗',
  '✅',
];

/// Main screen: today's checklist of habits plus progress and management.
class HabitListScreen extends StatefulWidget {
  const HabitListScreen({super.key});

  @override
  State<HabitListScreen> createState() => _HabitListScreenState();
}

class _HabitListScreenState extends State<HabitListScreen> {
  final HabitStore _store = HabitStore();

  Future<void> _showAddHabitDialog() async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _AddHabitDialog(),
    );
    if (!mounted || result == null) return;
    _store.addHabit(result.$1, result.$2);
  }

  void _confirmDelete(Habit habit) {
    final index = _store.habits.indexWhere((h) => h.id == habit.id);
    final removed = _store.removeHabit(habit.id);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${removed.name}" deleted'),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.restore(removed, index),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stress stress067'),
        actions: [
          IconButton(
            tooltip: 'Mark all done',
            icon: const Icon(Icons.done_all),
            onPressed: _store.markAllDone,
          ),
          IconButton(
            tooltip: 'Reset today',
            icon: const Icon(Icons.restart_alt),
            onPressed: _store.resetToday,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddHabitDialog,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final habits = _store.habits;
          return Column(
            children: [
              _ProgressHeader(
                done: _store.doneToday,
                total: _store.total,
                progress: _store.progress,
              ),
              Expanded(
                child: habits.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
                        itemCount: habits.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) => _HabitCard(
                          habit: habits[index],
                          onToggle: () => _store.toggleToday(habits[index]),
                          onDelete: () => _confirmDelete(habits[index]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.done,
    required this.total,
    required this.progress,
  });

  final int done;
  final int total;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            todayLabel(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Daily checklist',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text('$done of $total done', style: theme.textTheme.labelLarge),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : progress,
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.habit,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = habit.isDoneToday;
    final streak = habit.currentStreak;
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Checkbox(value: done, onChanged: (_) => onToggle()),
                    Text(habit.emoji, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        habit.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                    if (streak > 0)
                      Tooltip(
                        message: 'Current streak',
                        child: Text(
                          '🔥 $streak day${streak == 1 ? '' : 's'}',
                          style: theme.textTheme.labelLarge,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                _WeekStrip(habit: habit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Row(
      children: [
        for (var i = 6; i >= 0; i--)
          Expanded(
            child: _DayDot(
              habit: habit,
              date: today.subtract(Duration(days: i)),
              isToday: i == 0,
            ),
          ),
      ],
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({required this.habit, required this.date, required this.isToday});

  final Habit habit;
  final DateTime date;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = habit.isDoneOn(dayKey(date));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          weekdayInitials[date.weekday - 1],
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done
                ? theme.colorScheme.primary
                : theme.colorScheme.secondaryContainer,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🌱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('No habits yet', style: theme.textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Tap "New habit" to start your daily checklist.',
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _AddHabitDialog extends StatefulWidget {
  const _AddHabitDialog();

  @override
  State<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<_AddHabitDialog> {
  final TextEditingController _controller = TextEditingController();
  String _emoji = _emojiChoices.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop((name, _emoji));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New habit'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
