import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../state/workout_store.dart';
import 'workout_editor.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openEditor(BuildContext context, Workout workout, {required bool isNew}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorkoutEditor(workout: workout, isNew: isNew),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Workout workout) async {
    final store = StoreScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete workout?'),
        content: Text('"${workout.title}" will be removed from the log.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) store.removeWorkout(workout.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final workouts = store.workouts;
    return Scaffold(
      appBar: AppBar(title: const Text('Workout Log')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(
          context,
          Workout(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            exercise: '',
            createdAt: DateTime.now(),
          ),
          isNew: true,
        ),
        icon: const Icon(Icons.add),
        label: const Text('New workout'),
      ),
      body: workouts.isEmpty
          ? const _EmptyState()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: workouts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final workout = workouts[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.fitness_center),
                    title: Text(
                      workout.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '${_formatDate(workout.createdAt)} · ${workout.summary}',
                    ),
                    onTap: () => _openEditor(context, workout, isNew: false),
                    trailing: IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _confirmDelete(context, workout),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.fitness_center, size: 72),
          SizedBox(height: 12),
          Text(
            'No workouts yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 4),
          Text('Tap New workout to log your first set.'),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}
