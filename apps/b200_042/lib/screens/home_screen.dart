import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../widgets/add_habit_sheet.dart';

const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _months = [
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

const List<String> _weekdayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DateTime _today = DateTime.now();
  late final List<Habit> _habits = _seedHabits();

  List<Habit> _seedHabits() {
    String key(int offset) =>
        Habit.dateKey(DateTime(_today.year, _today.month, _today.day + offset));

    return [
      Habit(
        id: 'read',
        name: 'Read for 20 minutes',
        emoji: '📚',
        completedDays: {key(0), key(-1), key(-2)},
      ),
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        completedDays: {key(0), key(-1)},
      ),
      Habit(
        id: 'move',
        name: 'Move your body',
        emoji: '🏃',
        completedDays: {key(-1), key(-2), key(-3)},
      ),
      Habit(
        id: 'focus',
        name: '10 minutes of focus',
        emoji: '🧘',
      ),
    ];
  }

  int get _doneCount =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  double get _progress =>
      _habits.isEmpty ? 0 : _doneCount / _habits.length;

  String get _longDate =>
      '${_weekdays[_today.weekday - 1]}, ${_months[_today.month - 1]} ${_today.day}';

  String get _motivation {
    if (_habits.isEmpty) return 'Add a habit to get started.';
    if (_progress == 0) return 'A fresh day. Check off your first habit.';
    if (_progress < 1) return 'Keep going — consistency builds streaks.';
    return 'Every habit checked. See you tomorrow!';
  }

  void _toggle(Habit habit) {
    setState(() => habit.toggle(_today));
  }

  Future<void> _openAddHabit() async {
    final draft = await showAddHabitSheet(context);
    if (draft == null || !mounted) return;
    setState(() {
      _habits.add(
        Habit(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: draft.name,
          emoji: draft.emoji,
        ),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added "${draft.name}"')),
    );
  }

  void _delete(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index < 0) return;
    setState(() => _habits.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${habit.name}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            if (!mounted) return;
            setState(() {
              final insertAt =
                  index > _habits.length ? _habits.length : index;
              _habits.insert(insertAt, habit);
            });
          },
        ),
      ),
    );
  }

  void _resetToday() {
    if (_habits.every((habit) => !habit.isCompletedOn(_today))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nothing to reset yet.')),
      );
      return;
    }
    setState(() {
      for (final habit in _habits) {
        habit.completedDays.remove(Habit.dateKey(_today));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cleared today's checks.")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Tracker'),
        actions: [
          IconButton(
            tooltip: 'Clear today',
            onPressed: _resetToday,
            icon: const Icon(Icons.restart_alt_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabit,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: _habits.isEmpty
          ? _buildEmptyState(context)
          : ListView(
              key: const Key('habit-checklist'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                _buildHeader(context),
                const SizedBox(height: 20),
                _buildWeekStrip(context),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(
                      "Today's checklist",
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      '$_doneCount/${_habits.length}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._habits.map(
                  (habit) => _HabitTile(
                    habit: habit,
                    done: habit.isCompletedOn(_today),
                    streak: habit.currentStreak(_today),
                    onToggle: () => _toggle(habit),
                    onDelete: () => _delete(habit),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.secondaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: _progress,
                    strokeWidth: 8,
                    strokeCap: StrokeCap.round,
                    backgroundColor:
                        scheme.surface.withValues(alpha: 0.35),
                    valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                  ),
                ),
                Text(
                  '${(_progress * 100).round()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _longDate,
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w600,
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _progress == 1
                      ? 'All done — nice work!'
                      : '$_doneCount of ${_habits.length} habits done',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _motivation,
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekStrip(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final days = List.generate(
      7,
      (index) => DateTime(_today.year, _today.month, _today.day - 6 + index),
    );
    final todayKey = Habit.dateKey(_today);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Last 7 days',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: days.map((day) {
            final ratio = _habits.isEmpty
                ? 0.0
                : _habits.where((habit) => habit.isCompletedOn(day)).length /
                    _habits.length;
            final isToday = Habit.dateKey(day) == todayKey;
            final fillColor = ratio == 0
                ? scheme.surfaceContainerHighest
                : Color.alphaBlend(
                    scheme.primary.withValues(alpha: 0.15 + 0.8 * ratio),
                    scheme.surface,
                  );

            return Expanded(
              child: Column(
                children: [
                  Text(
                    _weekdayInitials[day.weekday - 1],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isToday
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fillColor,
                      border: isToday
                          ? Border.all(color: scheme.primary, width: 2)
                          : null,
                    ),
                    child: Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ratio > 0.5
                            ? scheme.onPrimary
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.checklist_rounded, size: 72, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              'No habits yet',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first habit and start checking off the days.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _openAddHabit,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add a habit'),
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
    required this.done,
    required this.streak,
    required this.onToggle,
    required this.onDelete,
  });

  final Habit habit;
  final bool done;
  final int streak;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey('habit-${habit.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete(),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: scheme.errorContainer,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(
            Icons.delete_outline_rounded,
            color: scheme.onErrorContainer,
          ),
        ),
        child: Material(
          color: done
              ? scheme.primaryContainer.withValues(alpha: 0.55)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onToggle,
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.surface.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      habit.emoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            decoration:
                                done ? TextDecoration.lineThrough : null,
                            color: done
                                ? scheme.onSurface.withValues(alpha: 0.6)
                                : scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 15,
                              color: streak > 0
                                  ? scheme.tertiary
                                  : scheme.outline,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              streak == 0
                                  ? 'No streak yet'
                                  : '$streak day${streak == 1 ? '' : 's'} streak',
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? scheme.primary : Colors.transparent,
                      border: Border.all(
                        color: done ? scheme.primary : scheme.outline,
                        width: 2,
                      ),
                    ),
                    child: done
                        ? Icon(Icons.check_rounded,
                            size: 18, color: scheme.onPrimary)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
