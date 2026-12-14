import 'package:flutter/material.dart';

import '../models/workout_entry.dart';
import '../state/workout_log.dart';
import '../widgets/add_workout_sheet.dart';

class WorkoutLogScreen extends StatefulWidget {
  const WorkoutLogScreen({super.key});

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  late final WorkoutLog _log;

  @override
  void initState() {
    super.initState();
    _log = WorkoutLog(withSampleData: true);
  }

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  Future<void> _openAddSheet() async {
    final entry = await showModalBottomSheet<WorkoutEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddWorkoutSheet(),
    );
    if (entry == null) return;

    _log.addEntry(
      exercise: entry.exercise,
      sets: entry.sets,
      reps: entry.reps,
      weight: entry.weight,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Logged ${entry.exercise}'),
        ),
      );
  }

  void _removeEntry(WorkoutEntry entry) {
    _log.removeEntry(entry.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Removed ${entry.exercise}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _log.addEntry(
              exercise: entry.exercise,
              sets: entry.sets,
              reps: entry.reps,
              weight: entry.weight,
            ),
          ),
        ),
      );
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear workout log?'),
        content: const Text('This removes every logged exercise.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) _log.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _log,
      builder: (context, _) {
        final entries = _log.entries;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: [
              if (!_log.isEmpty)
                IconButton(
                  tooltip: 'Clear log',
                  onPressed: _confirmClear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: entries.isEmpty
              ? _EmptyState(onAdd: _openAddSheet)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _SummaryCard(log: _log),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Exercises',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          '${entries.length} logged',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final entry in entries)
                      Dismissible(
                        key: ValueKey(entry.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _removeEntry(entry),
                        background: _DismissBackground(
                          color: Theme.of(context).colorScheme.errorContainer,
                        ),
                        child: _EntryCard(entry: entry),
                      ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddSheet,
            icon: const Icon(Icons.add),
            label: const Text('Log exercise'),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WORKOUT TOTALS',
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 1.4,
              color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _SummaryStat(value: '${log.totalSets}', label: 'Sets'),
              _SummaryDivider(color: scheme.onPrimaryContainer),
              _SummaryStat(value: '${log.totalReps}', label: 'Reps'),
              _SummaryDivider(color: scheme.onPrimaryContainer),
              _SummaryStat(
                value: _formatNumber(log.totalVolume),
                label: 'Volume (kg)',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  const _SummaryDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 42,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: color.withValues(alpha: 0.2),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});

  final WorkoutEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: scheme.secondaryContainer,
              child: Text(
                _emojiFor(entry.exercise),
                style: const TextStyle(fontSize: 22),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.exercise,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${entry.sets} sets × ${entry.reps} reps',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (!entry.isBodyweight)
                    Text(
                      '${_formatWeight(entry.weight)} kg per set',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  entry.isBodyweight
                      ? '${entry.totalReps}'
                      : _formatNumber(entry.volume),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  entry.isBodyweight ? 'reps' : 'kg',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DismissBackground extends StatelessWidget {
  const _DismissBackground({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(
        Icons.delete_outline,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('No exercises yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Log your first set to start tracking sets, reps, and volume.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Log your first exercise'),
            ),
          ],
        ),
      ),
    );
  }
}

String _emojiFor(String exercise) {
  final name = exercise.toLowerCase();
  if (name.contains('bench') || name.contains('chest') || name.contains('press')) {
    return '🏋️';
  }
  if (name.contains('squat') ||
      name.contains('deadlift') ||
      name.contains('leg') ||
      name.contains('lunge')) {
    return '🦵';
  }
  if (name.contains('run') ||
      name.contains('cardio') ||
      name.contains('sprint') ||
      name.contains('bike')) {
    return '🏃';
  }
  if (name.contains('row') ||
      name.contains('pull') ||
      name.contains('curl') ||
      name.contains('arm') ||
      name.contains('back')) {
    return '💪';
  }
  return '🔥';
}

String _formatWeight(double weight) {
  if (weight == weight.roundToDouble()) return weight.toInt().toString();
  return weight.toStringAsFixed(1);
}

String _formatNumber(num value) {
  final rounded = value.roundToDouble();
  final text = value == rounded
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
  final parts = text.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return parts.length > 1 ? '${buffer.toString()}.${parts[1]}' : buffer.toString();
}
