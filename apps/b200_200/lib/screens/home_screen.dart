import 'package:flutter/material.dart';

import '../models/exercise_entry.dart';
import '../state/workout_log.dart';
import '../utils/exercise_style.dart';
import '../widgets/add_exercise_sheet.dart';
import '../widgets/exercise_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.log});

  final WorkoutLog log;

  Future<void> _openAddSheet(BuildContext context) async {
    final draft = await showModalBottomSheet<ExerciseDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: const AddExerciseSheet(),
      ),
    );
    if (draft != null) {
      log.add(draft);
    }
  }

  Future<void> _clearLog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text('This removes every exercise from today\'s log.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      log.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        final entries = log.entries;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 20,
            title: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.fitness_center,
                    color: scheme.onPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bound',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      'WORKOUT LOG',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'More',
                onSelected: (value) {
                  if (value == 'clear') {
                    _clearLog(context);
                  }
                },
                itemBuilder: (menuContext) => [
                  PopupMenuItem<String>(
                    value: 'clear',
                    enabled: entries.isNotEmpty,
                    child: const Text('Clear log'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          body: entries.isEmpty
              ? _EmptyState(
                  onAdd: () => _openAddSheet(context),
                  onQuickAdd: log.add,
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _SummaryCard(log: log),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          'Today\'s exercises',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text(
                          entries.length == 1
                              ? '1 logged'
                              : '${entries.length} logged',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final entry in entries)
                      ExerciseCard(
                        key: ValueKey<String>(entry.id),
                        entry: entry,
                        onToggleSet: (index) => log.toggleSet(entry, index),
                        onDelete: () => log.remove(entry),
                      ),
                    const SizedBox(height: 8),
                  ],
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
    final progress = log.totalSets == 0
        ? 0.0
        : (log.completedSets / log.totalSets).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.secondaryContainer],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TODAY',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${log.completedSets} / ${log.totalSets} sets',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      log.exerciseCount == 1
                          ? '1 exercise in your log'
                          : '${log.exerciseCount} exercises in your log',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 68,
                height: 68,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        strokeCap: StrokeCap.round,
                        backgroundColor:
                            scheme.surface.withValues(alpha: 0.45),
                        color: scheme.primary,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(
            height: 1,
            color: scheme.onPrimaryContainer.withValues(alpha: 0.15),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _Stat(
                label: 'Reps',
                value: '${log.completedReps} / ${log.totalReps}',
              ),
              _Stat(
                label: 'Volume',
                value: '${formatWeight(log.volume)} kg',
              ),
              _Stat(
                label: 'Exercises',
                value: '${log.exerciseCount}',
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd, required this.onQuickAdd});

  final VoidCallback onAdd;
  final void Function(ExerciseDraft) onQuickAdd;

  static const List<ExerciseDraft> _quickStart = <ExerciseDraft>[
    ExerciseDraft(name: 'Bench Press', sets: 4, reps: 8, weight: 60),
    ExerciseDraft(name: 'Back Squat', sets: 4, reps: 6, weight: 80),
    ExerciseDraft(name: 'Deadlift', sets: 3, reps: 5, weight: 100),
    ExerciseDraft(name: 'Pull Up', sets: 3, reps: 8),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 96),
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              '🏋️',
              style: const TextStyle(fontSize: 44),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'No exercises yet',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Log your first movement, then tap each set as you complete it.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        Center(
          child: FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'QUICK START',
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final draft in _quickStart)
              ActionChip(
                avatar: Text(exerciseEmoji(draft.name)),
                label: Text(draft.name),
                onPressed: () => onQuickAdd(draft),
              ),
          ],
        ),
      ],
    );
  }
}
