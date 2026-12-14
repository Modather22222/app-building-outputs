import 'package:flutter/material.dart';

import '../models/workout_entry.dart';
import '../models/workout_log.dart';
import '../widgets/entry_form_sheet.dart';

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
    final now = DateTime.now();
    _log = WorkoutLog(
      seed: [
        WorkoutEntry(
          id: 'seed-bench',
          exercise: 'Bench Press',
          sets: 4,
          reps: 8,
          weightKg: 60,
          loggedAt: now.subtract(const Duration(minutes: 42)),
        ),
        WorkoutEntry(
          id: 'seed-squat',
          exercise: 'Back Squat',
          sets: 5,
          reps: 5,
          weightKg: 80,
          loggedAt: now.subtract(const Duration(minutes: 26)),
        ),
        WorkoutEntry(
          id: 'seed-pullup',
          exercise: 'Pull-Up',
          sets: 3,
          reps: 10,
          weightKg: 0,
          loggedAt: now.subtract(const Duration(minutes: 8)),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  Future<void> _openEntrySheet({WorkoutEntry? existing}) async {
    final entry = await showModalBottomSheet<WorkoutEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => EntryFormSheet(existing: existing),
    );
    if (entry == null) {
      return;
    }
    if (existing == null) {
      _log.add(entry);
    } else {
      _log.update(entry);
    }
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? '${entry.exercise} added to your log'
              : '${entry.exercise} updated',
        ),
      ),
    );
  }

  void _deleteEntry(WorkoutEntry entry) {
    _log.remove(entry.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${entry.exercise} removed')),
    );
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text(
          'This removes every exercise from the current session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    _log.clear();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Workout cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _log,
      builder: (context, child) {
        final theme = Theme.of(context);
        final entries = _log.entries;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: [
              IconButton(
                tooltip: 'Clear workout',
                onPressed: _log.isEmpty ? null : _confirmClear,
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _SummaryCard(log: _log),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Text(
                        'Recent exercises',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _log.exerciseCount == 1
                            ? '1 exercise'
                            : '${_log.exerciseCount} exercises',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (entries.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(onAdd: () => _openEntrySheet()),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = entries[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _EntryCard(
                            entry: entry,
                            onTap: () => _openEntrySheet(existing: entry),
                            onDelete: () => _deleteEntry(entry),
                          ),
                        );
                      },
                      childCount: entries.length,
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openEntrySheet(),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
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
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.fitness_center, color: colors.onPrimaryContainer),
                const SizedBox(width: 8),
                Text(
                  'Session summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _SummaryStat(
                    label: 'Sets',
                    value: '${log.totalSets}',
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Reps',
                    value: '${log.totalReps}',
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Volume',
                    value: '${log.totalVolumeKg.toStringAsFixed(0)} kg',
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

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: color.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final WorkoutEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.secondaryContainer,
                foregroundColor: colors.onSecondaryContainer,
                child: Icon(_iconFor(entry.exercise), size: 22),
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
                    const SizedBox(height: 4),
                    Text(
                      _detailLine(entry),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${entry.totalReps}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'total reps',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              IconButton(
                tooltip: 'Delete ${entry.exercise}',
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _detailLine(WorkoutEntry entry) {
    final weight = entry.hasWeight
        ? '${_formatNumber(entry.weightKg)} kg'
        : 'bodyweight';
    return '${entry.sets} sets x ${entry.reps} reps  •  $weight  •  '
        '${_formatTime(entry.loggedAt)}';
  }

  static String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  static String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static IconData _iconFor(String exercise) {
    final name = exercise.toLowerCase();
    if (name.contains('squat') || name.contains('lunge')) {
      return Icons.accessibility_new;
    }
    if (name.contains('run') ||
        name.contains('bike') ||
        name.contains('cardio') ||
        name.contains('row')) {
      return Icons.directions_run;
    }
    if (name.contains('stretch') ||
        name.contains('yoga') ||
        name.contains('plank')) {
      return Icons.self_improvement;
    }
    return Icons.fitness_center;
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
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No exercises logged',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Track your workout by adding an exercise with its sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
