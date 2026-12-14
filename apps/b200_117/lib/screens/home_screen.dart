import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../models/habit_store.dart';
import '../utils/date_labels.dart';
import '../widgets/habit_tile.dart';
import '../widgets/progress_card.dart';
import 'habit_editor_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = dateOnly(DateTime.now());

    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final List<Habit> habits = store.habits;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 78,
            titleSpacing: 20,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'Daily Checklist',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatFullDate(today),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: IconButton.filledTonal(
                  tooltip: 'About',
                  onPressed: () => _showAbout(context),
                  icon: const Icon(Icons.info_outline_rounded),
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                  children: <Widget>[
                    ProgressCard(store: store, today: today),
                    const SizedBox(height: 28),
                    Row(
                      children: <Widget>[
                        Text(
                          'Today',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          habits.isEmpty
                              ? 'No habits yet'
                              : '${habits.length} habits',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (habits.isEmpty)
                      _EmptyChecklist(
                        onAdd: () => openHabitEditor(context, store),
                      )
                    else
                      for (final Habit habit in habits)
                        HabitTile(
                          key: ValueKey<String>(habit.id),
                          habit: habit,
                          store: store,
                          today: today,
                          onEdit: () => openHabitEditor(
                            context,
                            store,
                            habit: habit,
                          ),
                          onDelete: () => _deleteHabit(context, habit),
                        ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        'Tap any day to update your history.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => openHabitEditor(context, store),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        );
      },
    );
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final int index = store.habits.indexWhere(
      (Habit item) => item.id == habit.id,
    );
    final Habit? removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${removed.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => store.restoreHabit(removed, index),
          ),
        ),
      );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Bound b200_117',
      applicationVersion: '1.0.0',
      children: <Widget>[
        const SizedBox(height: 8),
        const Text(
          'A simple daily habit tracker. Check off habits, review the last '
          'seven days, and build a streak. Your checklist is kept in memory '
          'for this demo.',
        ),
      ],
    );
  }
}

class _EmptyChecklist extends StatelessWidget {
  const _EmptyChecklist({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.checklist_rounded,
            size: 52,
            color: scheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Your checklist is empty',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Add your first habit and start building a routine today.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.tonalIcon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create a habit'),
          ),
        ],
      ),
    );
  }
}
