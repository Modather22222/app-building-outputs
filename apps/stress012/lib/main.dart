import 'package:flutter/material.dart';

void main() {
  runApp(const HabitTrackerApp());
}

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// One habit plus the set of days (normalized to midnight) it was completed.
class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.icon,
    Set<DateTime>? completedDays,
  }) : completedDays = completedDays ?? <DateTime>{};

  final String id;
  final String title;
  final IconData icon;
  final Set<DateTime> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(_dateOnly(day));

  void toggleDay(DateTime day) {
    final key = _dateOnly(day);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }
}

/// In-memory store for all habits and their completion history.
class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = [
    Habit(id: 'water', title: 'Drink 8 glasses of water', icon: Icons.water_drop),
    Habit(id: 'stretch', title: 'Morning stretch', icon: Icons.self_improvement),
    Habit(id: 'read', title: 'Read 20 minutes', icon: Icons.menu_book),
    Habit(id: 'walk', title: 'Walk 30 minutes', icon: Icons.directions_walk),
  ];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get doneToday {
    final today = _dateOnly(DateTime.now());
    return _habits.where((h) => h.completedDays.contains(today)).length;
  }

  int get totalToday => _habits.length;

  void addHabit(String title, IconData icon) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _habits.add(Habit(
      id: 'h${DateTime.now().microsecondsSinceEpoch}',
      title: trimmed,
      icon: icon,
    ));
    notifyListeners();
  }

  void toggleToday(String id) {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;
    _habits[index].toggleDay(DateTime.now());
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  /// Consecutive days completed, counting back from today (or yesterday when
  /// today is not done yet, so an unfinished today does not reset the streak).
  int streakOf(Habit habit) {
    var day = _dateOnly(DateTime.now());
    if (!habit.completedDays.contains(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.completedDays.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

const List<IconData> _iconChoices = [
  Icons.fitness_center,
  Icons.directions_run,
  Icons.directions_walk,
  Icons.water_drop,
  Icons.self_improvement,
  Icons.menu_book,
  Icons.bedtime,
  Icons.code,
  Icons.music_note,
  Icons.local_florist,
  Icons.favorite,
  Icons.sunny,
];

class HabitTrackerApp extends StatelessWidget {
  const HabitTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress012',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const ChecklistPage(),
    );
  }
}

class ChecklistPage extends StatefulWidget {
  const ChecklistPage({super.key});

  @override
  State<ChecklistPage> createState() => _ChecklistPageState();
}

class _ChecklistPageState extends State<ChecklistPage> {
  final HabitStore _store = HabitStore();

  Future<void> _showAddDialog() async {
    final titleController = TextEditingController();
    var selectedIcon = _iconChoices.first;
    final scheme = Theme.of(context).colorScheme;

    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New habit'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                autofocus: true,
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Meditate 10 minutes',
                ),
                onSubmitted: (_) {
                  if (titleController.text.trim().isNotEmpty) {
                    Navigator.of(dialogContext).pop(true);
                  }
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final icon in _iconChoices)
                    IconButton(
                      tooltip: 'Pick this icon',
                      onPressed: () => setDialogState(() => selectedIcon = icon),
                      icon: Icon(icon),
                      style: IconButton.styleFrom(
                        backgroundColor: icon == selectedIcon
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                      ),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: titleController,
              builder: (context, value, _) => FilledButton(
                onPressed: value.text.trim().isEmpty
                    ? null
                    : () => Navigator.of(dialogContext).pop(true),
                child: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );

    if (submitted ?? false) {
      _store.addHabit(titleController.text, selectedIcon);
    }
    titleController.dispose();
  }

  Future<bool> _confirmDelete(Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text('"${habit.title}" will be removed from your checklist.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress012')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: 'Add habit',
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final done = _store.doneToday;
          final total = _store.totalToday;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's checklist",
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text('$done of $total completed'),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: total == 0 ? 0.0 : done / total,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: total == 0
                    ? const _EmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: _store.habits.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) =>
                            _habitTile(context, _store.habits[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _habitTile(BuildContext context, Habit habit) {
    final scheme = Theme.of(context).colorScheme;
    final done = habit.isDoneOn(DateTime.now());
    return Dismissible(
      key: ValueKey(habit.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      confirmDismiss: (_) => _confirmDelete(habit),
      onDismissed: (_) => _store.deleteHabit(habit.id),
      child: ListTile(
        leading: Checkbox(
          value: done,
          onChanged: (_) => _store.toggleToday(habit.id),
        ),
        title: Text(habit.title),
        subtitle: _weekStrip(context, habit),
        trailing: Text(
          '🔥 ${_store.streakOf(habit)}',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      ),
    );
  }

  Widget _weekStrip(BuildContext context, Habit habit) {
    final scheme = Theme.of(context).colorScheme;
    final today = _dateOnly(DateTime.now());
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 6; i >= 0; i--)
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(right: 4, top: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: habit.isDoneOn(today.subtract(Duration(days: i)))
                  ? scheme.primary
                  : Colors.transparent,
              border: Border.all(
                color: habit.isDoneOn(today.subtract(Duration(days: i)))
                    ? scheme.primary
                    : scheme.outlineVariant,
              ),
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
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checklist, size: 64),
          SizedBox(height: 12),
          Text('No habits yet'),
          SizedBox(height: 4),
          Text('Tap + to add your first daily habit.'),
        ],
      ),
    );
  }
}
