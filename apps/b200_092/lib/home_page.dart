import 'package:flutter/material.dart';

import 'habit_store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddHabit(context),
        icon: const Icon(Icons.add),
        label: const Text('New habit'),
      ),
      body: AnimatedBuilder(
        animation: _store,
        builder: (BuildContext context, Widget? _) {
          final List<Habit> habits = _store.habits;
          final int done = _store.completedCount(today);
          final int total = habits.length;
          final double ratio = total == 0 ? 0 : done / total;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: <Widget>[
              _Header(today: today),
              const SizedBox(height: 16),
              _ProgressCard(done: done, total: total, ratio: ratio),
              const SizedBox(height: 24),
              Text(
                'Daily checklist',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              if (habits.isEmpty)
                const _EmptyState()
              else
                ...habits.map(
                  (Habit habit) => _HabitTile(
                    habit: habit,
                    today: today,
                    onToggle: () => _store.toggleToday(habit),
                    onDelete: () => _deleteHabit(context, habit),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    final int index = _store.habits.indexOf(habit);
    _store.removeHabit(habit);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${habit.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => _store.insertHabit(habit, index),
          ),
        ),
      );
  }

  Future<void> _showAddHabit(BuildContext context) async {
    final _NewHabit? result = await showDialog<_NewHabit>(
      context: context,
      builder: (BuildContext context) => const _AddHabitDialog(),
    );
    if (result != null) {
      _store.addHabit(name: result.name, icon: result.icon, color: result.color);
    }
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.today});

  final DateTime today;

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = <String>[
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

  String get _greeting {
    final int hour = today.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String date = '${_weekdays[today.weekday - 1]}, '
        '${_months[today.month - 1]} ${today.day}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          _greeting,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          date,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.done,
    required this.total,
    required this.ratio,
  });

  final int done;
  final int total;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String headline;
    final String caption;
    if (total == 0) {
      headline = 'No habits yet';
      caption = 'Add your first habit to begin.';
    } else if (done == total) {
      headline = 'All done for today!';
      caption = 'Every habit is checked off. Nice work.';
    } else {
      headline = 'Keep the momentum going';
      caption = '$done of $total habits completed';
    }
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    headline,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$done/$total',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 10,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              caption,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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
    required this.today,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final DateTime today;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool done = habit.isCompletedOn(today);
    final int streak = habit.streakEndingOn(today);
    final String subtitle = streak == 0
        ? 'Start a new streak'
        : '$streak day${streak == 1 ? '' : 's'} streak';

    return Dismissible(
      key: ValueKey<String>(habit.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: CheckboxListTile(
          value: done,
          onChanged: (_) => onToggle(),
          controlAffinity: ListTileControlAffinity.trailing,
          secondary: CircleAvatar(
            backgroundColor: habit.color.withValues(alpha: 0.16),
            child: Icon(habit.icon, color: habit.color),
          ),
          title: Text(
            habit.name,
            style: theme.textTheme.titleMedium?.copyWith(
              decoration: done ? TextDecoration.lineThrough : null,
              color: done ? theme.colorScheme.onSurfaceVariant : null,
            ),
          ),
          subtitle: Row(
            children: <Widget>[
              Icon(
                Icons.local_fire_department,
                size: 16,
                color: streak > 0
                    ? const Color(0xFFFF8A3D)
                    : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(subtitle),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.checklist_rtl,
            size: 56,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Your checklist is empty',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "New habit" to add something you want to do daily.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _NewHabit {
  const _NewHabit({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

class _AddHabitDialog extends StatefulWidget {
  const _AddHabitDialog();

  @override
  State<_AddHabitDialog> createState() => _AddHabitDialogState();
}

class _AddHabitDialogState extends State<_AddHabitDialog> {
  static const List<IconData> _icons = <IconData>[
    Icons.water_drop_outlined,
    Icons.fitness_center,
    Icons.menu_book_outlined,
    Icons.self_improvement,
    Icons.bedtime_outlined,
    Icons.directions_walk,
    Icons.restaurant_outlined,
    Icons.brush_outlined,
  ];

  static const List<Color> _colors = <Color>[
    Color(0xFF4C6FFF),
    Color(0xFF29B6F6),
    Color(0xFF26A69A),
    Color(0xFF66BB6A),
    Color(0xFFFFA726),
    Color(0xFFEF5350),
    Color(0xFFAB47BC),
  ];

  final TextEditingController _controller = TextEditingController();
  IconData _selectedIcon = _icons.first;
  Color _selectedColor = _colors.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(
      _NewHabit(name: name, icon: _selectedIcon, color: _selectedColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      title: const Text('New habit'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for 10 minutes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text('Icon', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _icons.map((IconData icon) {
                final bool selected = icon == _selectedIcon;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? _selectedColor.withValues(alpha: 0.18)
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? _selectedColor
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Icon(icon, size: 22),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: _colors.map((Color color) {
                final bool selected = color == _selectedColor;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => _selectedColor = color),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? theme.colorScheme.onSurface
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
