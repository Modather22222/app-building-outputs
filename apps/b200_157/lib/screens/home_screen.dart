import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_tile.dart';

const List<String> _monthNames = <String>[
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

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String _prettyDate(DateTime date, {required bool isToday}) {
  final month = _monthNames[date.month - 1];
  if (isToday) {
    return 'Today · $month ${date.day}';
  }
  return '${_weekdayNames[date.weekday - 1]}, $month ${date.day}';
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (BuildContext context, Widget? child) {
        final theme = Theme.of(context);
        final selected = store.selectedDate;
        final isToday =
            DateUtils.isSameDay(DateUtils.dateOnly(DateTime.now()), selected);

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Habit Tracker',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  _prettyDate(selected, isToday: isToday),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddHabit(context),
            icon: const Icon(Icons.add),
            label: const Text('New habit'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: <Widget>[
              _ProgressCard(store: store),
              const SizedBox(height: 16),
              _DateStrip(store: store),
              const SizedBox(height: 20),
              _SectionHeader(total: store.total, done: store.doneCount),
              const SizedBox(height: 8),
              if (store.total == 0)
                _EmptyState(onAdd: () => _openAddHabit(context))
              else
                for (final habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Dismissible(
                      key: ValueKey<String>(habit.id),
                      direction: DismissDirection.endToStart,
                      background: _DeleteBackground(
                        color: theme.colorScheme.error,
                      ),
                      onDismissed: (DismissDirection direction) =>
                          _deleteHabit(context, habit),
                      child: HabitTile(
                        habit: habit,
                        date: store.selectedDate,
                        onToggle: () => store.toggleHabit(habit.id),
                      ),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openAddHabit(BuildContext context) async {
    final draft = await showModalBottomSheet<HabitDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (BuildContext context) => const AddHabitSheet(),
    );
    if (draft != null) {
      store.addHabit(draft.name, draft.emoji, draft.color);
    }
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final index = store.habits.indexWhere((Habit h) => h.id == habit.id);
    final removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${removed.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed, index),
          ),
        ),
      );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = store.progress;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: theme.colorScheme.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(18),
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
                      strokeCap: StrokeCap.round,
                      backgroundColor: theme.colorScheme.onPrimaryContainer
                          .withValues(alpha: 0.15),
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${store.doneCount} of ${store.total} habits done',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _message(store),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer
                          .withValues(alpha: 0.8),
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

  String _message(HabitStore store) {
    if (store.total == 0) {
      return 'Add your first habit to start your day.';
    }
    if (store.doneCount == store.total) {
      return 'Perfect day — every habit checked. 🎉';
    }
    if (store.progress >= 0.5) {
      return 'Great momentum. Keep it going!';
    }
    if (store.doneCount > 0) {
      return 'Nice start. One check at a time.';
    }
    return 'A fresh day. Pick one habit to begin.';
  }
}

class _DateStrip extends StatelessWidget {
  const _DateStrip({required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final days = <DateTime>[
      for (var offset = 6; offset >= 0; offset--)
        DateTime(today.year, today.month, today.day - offset),
    ];

    return Row(
      children: <Widget>[
        for (final day in days)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _DayChip(
                day: day,
                selected: DateUtils.isSameDay(day, store.selectedDate),
                done: store.doneCountOn(day),
                total: store.total,
                onTap: () => store.selectDate(day),
              ),
            ),
          ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.selected,
    required this.done,
    required this.total,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final int done;
  final int total;
  final VoidCallback onTap;

  static const List<String> _initials = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground =
        selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;
    final muted = selected
        ? theme.colorScheme.onPrimary.withValues(alpha: 0.7)
        : theme.colorScheme.onSurfaceVariant;
    final accent =
        selected ? theme.colorScheme.onPrimary : theme.colorScheme.primary;
    final allDone = total > 0 && done == total;
    final someDone = done > 0 && !allDone;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _initials[day.weekday - 1],
                style: theme.textTheme.labelSmall?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day}',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: allDone
                      ? accent
                      : (someDone
                          ? accent.withValues(alpha: 0.45)
                          : Colors.transparent),
                  border: (allDone || someDone)
                      ? null
                      : Border.all(
                          color: selected
                              ? theme.colorScheme.onPrimary.withValues(
                                  alpha: 0.3,
                                )
                              : theme.colorScheme.outlineVariant,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          'Daily checklist',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (total > 0)
          Text(
            '$done/$total',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.checklist_rounded,
            size: 56,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text('No habits yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Create a habit and check it off each day.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add a habit'),
          ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}
