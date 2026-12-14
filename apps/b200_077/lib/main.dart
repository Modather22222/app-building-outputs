import 'package:flutter/material.dart';

void main() {
  runApp(const HabitApp());
}

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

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

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String _formatLongDate(DateTime d) =>
    '${_weekdayNames[d.weekday - 1]}, ${_monthNames[d.month - 1]} ${d.day}';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String id;
  final String name;
  final String emoji;
  final Color color;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 100;

  static const List<Color> _palette = <Color>[
    Color(0xFF4C6FFF),
    Color(0xFFFF8A3D),
    Color(0xFF9C6ADE),
    Color(0xFF2FB37A),
    Color(0xFFE85C8A),
    Color(0xFF14B8A6),
  ];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool isDone(Habit habit, [DateTime? day]) {
    final d = day ?? DateTime.now();
    return _completions[habit.id]?.contains(dateKey(d)) ?? false;
  }

  void toggle(Habit habit, [DateTime? day]) {
    final d = day ?? DateTime.now();
    final set = _completions.putIfAbsent(habit.id, () => <String>{});
    if (!set.add(dateKey(d))) {
      set.remove(dateKey(d));
    }
    notifyListeners();
  }

  int completedToday() {
    final now = DateTime.now();
    return _habits.where((Habit h) => isDone(h, now)).length;
  }

  int streakOf(Habit habit) {
    final now = DateTime.now();
    var day = DateTime(now.year, now.month, now.day);
    if (!isDone(habit, day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (isDone(habit, day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  void addHabit(String name, String emoji) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name,
        emoji: emoji,
        color: _palette[(_habits.length) % _palette.length],
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((Habit h) => h.id == habit.id);
    _completions.remove(habit.id);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();

    final Habit water = Habit(
      id: 'water',
      name: 'Drink water',
      emoji: '💧',
      color: const Color(0xFF2196F3),
    );
    final Habit read = Habit(
      id: 'read',
      name: 'Read 10 pages',
      emoji: '📚',
      color: const Color(0xFFFF8A3D),
    );
    final Habit meditate = Habit(
      id: 'meditate',
      name: 'Meditate',
      emoji: '🧘',
      color: const Color(0xFF9C6ADE),
    );
    final Habit exercise = Habit(
      id: 'exercise',
      name: 'Exercise',
      emoji: '🏃',
      color: const Color(0xFF2FB37A),
    );
    final Habit journal = Habit(
      id: 'journal',
      name: 'Journal',
      emoji: '✍️',
      color: const Color(0xFFE85C8A),
    );

    _habits.addAll(<Habit>[water, read, meditate, exercise, journal]);

    void mark(Habit habit, List<int> daysAgo) {
      final set = _completions.putIfAbsent(habit.id, () => <String>{});
      for (final int offset in daysAgo) {
        set.add(dateKey(DateTime(now.year, now.month, now.day - offset)));
      }
    }

    mark(water, <int>[0, 1, 2]);
    mark(read, <int>[0, 1]);
    mark(meditate, <int>[1, 2, 3]);
    mark(exercise, <int>[0]);
  }
}

class HabitApp extends StatelessWidget {
  const HabitApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color seed = Color(0xFF4C6FFF);
    return MaterialApp(
      title: 'Daily Habits',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const HabitHomePage(),
    );
  }
}

class HabitHomePage extends StatefulWidget {
  const HabitHomePage({super.key});

  @override
  State<HabitHomePage> createState() => _HabitHomePageState();
}

class _HabitHomePageState extends State<HabitHomePage> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _showAddHabit() async {
    final TextEditingController nameController = TextEditingController();
    const List<String> emojis = <String>[
      '✅',
      '💧',
      '📚',
      '🏃',
      '🧘',
      '✍️',
      '🥗',
      '😴',
      '🎯',
      '🌱',
      '💪',
      '🎸',
    ];
    String selected = emojis.first;

    final String? created = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) {
            void submit() {
              final String name = nameController.text.trim();
              if (name.isNotEmpty) {
                Navigator.of(dialogContext).pop(name);
              }
            }

            return AlertDialog(
              title: const Text('New habit'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Habit name',
                        hintText: 'e.g. Walk 10 minutes',
                      ),
                      onSubmitted: (_) => submit(),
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
                        for (final String emoji in emojis)
                          ChoiceChip(
                            label: Text(
                              emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                            selected: selected == emoji,
                            onSelected: (_) =>
                                setDialogState(() => selected = emoji),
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
                  onPressed: submit,
                  child: const Text('Add habit'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    if (created != null) {
      _store.addHabit(created, selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Habits'),
        centerTitle: false,
      ),
      body: AnimatedBuilder(
        animation: _store,
        builder: (BuildContext context, Widget? _) {
          final List<Habit> habits = _store.habits;
          final DateTime now = DateTime.now();
          final int done = _store.completedToday();
          final int total = habits.length;
          final double progress = total == 0 ? 0 : done / total;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: <Widget>[
              _buildProgressCard(done, total, progress, now),
              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  Text(
                    "Today's checklist",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '$done of $total',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (habits.isEmpty)
                _buildEmptyState()
              else
                for (final Habit habit in habits)
                  _buildHabitTile(habit, now),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddHabit,
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
    );
  }

  Widget _buildProgressCard(
    int done,
    int total,
    double progress,
    DateTime now,
  ) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String message;
    if (total == 0) {
      message = 'Add your first habit to get started.';
    } else if (done == total) {
      message = 'All done — great job! 🎉';
    } else {
      message = 'Keep going, ${total - done} to go.';
    }

    return Card(
      elevation: 0,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _formatLongDate(now),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 64,
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 6,
                      backgroundColor:
                          scheme.onPrimaryContainer.withValues(alpha: 0.15),
                      color: scheme.primary,
                    ),
                  ),
                  Text(
                    '$done/$total',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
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

  Widget _buildEmptyState() {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: <Widget>[
          Icon(Icons.checklist_rounded, size: 56, color: scheme.primary),
          const SizedBox(height: 12),
          Text(
            'No habits yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "New habit" to build your daily checklist.',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitTile(Habit habit, DateTime now) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool done = _store.isDone(habit, now);
    final int streak = _store.streakOf(habit);
    final String streakText =
        streak == 1 ? '1 day streak' : '$streak day streak';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _store.toggle(habit, now),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: habit.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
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
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                                color: done
                                    ? scheme.onSurfaceVariant
                                    : scheme.onSurface,
                              ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: <Widget>[
                        ..._weekDots(habit, now),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            streak > 0 ? '🔥 $streakText' : 'Start a streak',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: done,
                onChanged: (_) => _store.toggle(habit, now),
                activeColor: habit.color,
              ),
              PopupMenuButton<String>(
                tooltip: 'Habit options',
                icon: const Icon(Icons.more_vert, size: 20),
                onSelected: (String value) {
                  if (value == 'delete') {
                    _store.removeHabit(habit);
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _weekDots(Habit habit, DateTime today) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String todayKey = dateKey(today);
    return <Widget>[
      for (int i = 6; i >= 0; i--)
        Builder(
          builder: (BuildContext context) {
            final DateTime day =
                DateTime(today.year, today.month, today.day - i);
            final bool done = _store.isDone(habit, day);
            final bool isToday = dateKey(day) == todayKey;
            return Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? habit.color
                    : scheme.surfaceContainerHighest,
                border: isToday
                    ? Border.all(color: habit.color, width: 1.5)
                    : null,
              ),
            );
          },
        ),
    ];
  }
}
