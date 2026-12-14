import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';

const List<String> _weekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _dateLabel(DateTime date, DateTime today) {
  if (DateUtils.isSameDay(date, today)) return 'Today';
  final yesterday = today.subtract(const Duration(days: 1));
  if (DateUtils.isSameDay(date, yesterday)) return 'Yesterday';
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';
}

String _fullDate(DateTime date) {
  return '${_weekdays[date.weekday - 1]}, ${_months[date.month - 1]} '
      '${date.day}, ${date.year}';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitStore _store = HabitStore();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = dateOnly(DateTime.now());
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  bool get _isToday => DateUtils.isSameDay(_selectedDate, DateTime.now());

  void _shiftDay(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
  }

  Future<void> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text('Remove "${habit.name}" and its history?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      _store.removeHabit(habit.id);
    }
  }

  Future<void> _openAddHabit() async {
    const List<String> emojis = <String>[
      '💧',
      '🏃',
      '📖',
      '🧘',
      '🥗',
      '😴',
      '💪',
      '✍️',
      '🎯',
      '🌱',
      '🧹',
      '🚭',
    ];
    final controller = TextEditingController();
    var selectedEmoji = emojis.first;
    var showError = false;

    final result = await showDialog<({String name, String emoji})>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('New habit'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextField(
                      controller: controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Walk the dog',
                        errorText:
                            showError ? 'Please enter a name' : null,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Pick an icon',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final emoji in emojis)
                          ChoiceChip(
                            label: Text(
                              emoji,
                              style: const TextStyle(fontSize: 18),
                            ),
                            selected: emoji == selectedEmoji,
                            onSelected: (_) =>
                                setDialogState(() => selectedEmoji = emoji),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = controller.text.trim();
                    if (name.isEmpty) {
                      setDialogState(() => showError = true);
                      return;
                    }
                    Navigator.of(dialogContext).pop(
                      (name: name, emoji: selectedEmoji),
                    );
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
    if (result == null) return;
    _store.addHabit(name: result.name, emoji: result.emoji);
  }

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Habits'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                _fullDate(today),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final habits = _store.habits;
          final done = _store.doneCountOn(_selectedDate);
          final total = habits.length;
          final progress = total == 0 ? 0.0 : done / total;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                children: <Widget>[
                  _DateNavigator(
                    selectedDate: _selectedDate,
                    label: _dateLabel(_selectedDate, today),
                    canGoForward: !_isToday,
                    onPrevious: () => _shiftDay(-1),
                    onNext: () => _shiftDay(1),
                  ),
                  const SizedBox(height: 12),
                  _ProgressCard(
                    done: done,
                    total: total,
                    progress: progress,
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: habits.isEmpty
                        ? const _EmptyState()
                        : ListView.separated(
                            padding: const EdgeInsets.only(bottom: 96),
                            itemCount: habits.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final habit = habits[index];
                              return _HabitTile(
                                habit: habit,
                                date: _selectedDate,
                                onToggle: () =>
                                    _store.toggleHabit(habit, _selectedDate),
                                onDelete: () => _confirmDelete(habit),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DateNavigator extends StatelessWidget {
  const _DateNavigator({
    required this.selectedDate,
    required this.label,
    required this.canGoForward,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime selectedDate;
  final String label;
  final bool canGoForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Previous day',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(label, style: theme.textTheme.titleMedium),
                Text(
                  _fullDate(selectedDate),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Next day',
            onPressed: canGoForward ? onNext : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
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
    final scheme = theme.colorScheme;
    final String message;
    if (total == 0) {
      message = 'Add your first habit to begin.';
    } else if (done == total) {
      message = 'All habits complete — nice work!';
    } else {
      message = 'Keep going, ${total - done} to go.';
    }

    return Card(
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: 68,
              height: 68,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 7,
                      backgroundColor:
                          scheme.onPrimaryContainer.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '$done of $total done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onPrimaryContainer,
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

class _HabitTile extends StatelessWidget {
  const _HabitTile({
    required this.habit,
    required this.date,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDone = habit.isDoneOn(date);
    final streak = habit.streak(date);
    final subtitle = streak == 0
        ? 'Not started yet'
        : '🔥 $streak day${streak == 1 ? '' : 's'} in a row';

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggle,
        onLongPress: onDelete,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 24,
                backgroundColor: scheme.secondaryContainer,
                child: Text(
                  habit.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                        color: isDone
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,
                size: 30,
                color: isDone ? scheme.primary : scheme.outline,
                semanticLabel: isDone ? 'Completed' : 'Not completed',
              ),
            ],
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
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            Icons.event_available_rounded,
            size: 56,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text('No habits yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "New habit" to build your daily checklist.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
