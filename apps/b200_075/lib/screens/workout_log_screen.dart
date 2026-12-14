import 'package:flutter/material.dart';

import '../models/workout_entry.dart';
import '../state/workout_store.dart';
import '../widgets/add_entry_sheet.dart';

class WorkoutLogScreen extends StatelessWidget {
  const WorkoutLogScreen({super.key, required this.store});

  final WorkoutStore store;

  void _openAddSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext context) => AddEntrySheet(store: store),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final bool? shouldClear = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear workout log?'),
          content: const Text(
            'This removes every logged exercise. This cannot be undone.',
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
        );
      },
    );
    if (shouldClear ?? false) {
      store.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (BuildContext context, Widget? child) {
        final List<WorkoutEntry> entries = store.entries;
        final ThemeData theme = Theme.of(context);
        final ColorScheme colors = theme.colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: <Widget>[
              IconButton(
                onPressed: entries.isEmpty
                    ? null
                    : () => _confirmClear(context),
                icon: const Icon(Icons.delete_sweep_outlined),
                tooltip: 'Clear log',
              ),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Log set'),
          ),
          body: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: _SummaryCard(
                  entries: entries.length,
                  sets: store.totalSets,
                  reps: store.totalReps,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      'Recent sets',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${entries.length} logged',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: entries.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (BuildContext context, int index) {
                          return _EntryCard(
                            entry: entries[index],
                            onDismissed: () {
                              final WorkoutEntry removed = entries[index];
                              store.removeEntry(removed.id);
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${removed.exercise} removed',
                                    ),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      onPressed: () {
                                        store.addEntry(
                                          exercise: removed.exercise,
                                          sets: removed.sets,
                                          reps: removed.reps,
                                          loggedAt: removed.loggedAt,
                                        );
                                      },
                                    ),
                                  ),
                                );
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.entries,
    required this.sets,
    required this.reps,
  });

  final int entries;
  final int sets;
  final int reps;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[colors.primaryContainer, colors.secondaryContainer],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'TRAINING SUMMARY',
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keep showing up',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.fitness_center,
                size: 34,
                color: colors.onPrimaryContainer,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              Expanded(
                child: _Stat(label: 'Entries', value: '$entries'),
              ),
              Expanded(
                child: _Stat(label: 'Total sets', value: '$sets'),
              ),
              Expanded(
                child: _Stat(label: 'Total reps', value: '$reps'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onPrimaryContainer,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: colors.onPrimaryContainer.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.onDismissed});

  final WorkoutEntry entry;
  final VoidCallback onDismissed;

  static const Map<String, IconData> _iconHints = <String, IconData>{
    'squat': Icons.accessibility_new,
    'lunge': Icons.accessibility_new,
    'deadlift': Icons.fitness_center,
    'press': Icons.fitness_center,
    'bench': Icons.fitness_center,
    'curl': Icons.sports_gymnastics,
    'pull': Icons.sports_gymnastics,
    'row': Icons.sports_gymnastics,
    'run': Icons.directions_run,
    'bike': Icons.directions_bike,
    'plank': Icons.self_improvement,
  };

  IconData get _icon {
    final String name = entry.exercise.toLowerCase();
    for (final MapEntry<String, IconData> hint in _iconHints.entries) {
      if (name.contains(hint.key)) {
        return hint.value;
      }
    }
    return Icons.fitness_center;
  }

  String _formatLoggedAt() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime day = DateTime(
      entry.loggedAt.year,
      entry.loggedAt.month,
      entry.loggedAt.day,
    );
    final int daysAgo = today.difference(day).inDays;
    final String time =
        '${entry.loggedAt.hour.toString().padLeft(2, '0')}:'
        '${entry.loggedAt.minute.toString().padLeft(2, '0')}';

    if (daysAgo == 0) {
      return 'Today · $time';
    }
    if (daysAgo == 1) {
      return 'Yesterday · $time';
    }
    return '${entry.loggedAt.day}/${entry.loggedAt.month}/'
        '${entry.loggedAt.year} · $time';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Dismissible(
      key: ValueKey<String>(entry.id),
      direction: DismissDirection.endToStart,
      onDismissed: (DismissDirection direction) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
      ),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                radius: 24,
                backgroundColor: colors.primaryContainer,
                child: Icon(_icon, color: colors.onPrimaryContainer),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      entry.exercise,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${entry.sets} sets × ${entry.reps} reps',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatLoggedAt(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.outline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: <Widget>[
                    Text(
                      '${entry.totalReps}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                    Text(
                      'reps',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                  ],
                ),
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.fitness_center, size: 64, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              'No sets logged yet',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Log set" to record your first exercise, then swipe '
              'left on an entry to remove it.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
