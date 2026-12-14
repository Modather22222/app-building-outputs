import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../models/habit_store.dart';
import '../utils/date_labels.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.store,
    required this.today,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final HabitStore store;
  final DateTime today;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool done = habit.isCompletedOn(today);
    final int streak = habit.currentStreak;
    final Color color = habit.color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: done
            ? Color.alphaBlend(color.withValues(alpha: 0.14), scheme.surface)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => store.toggleHabit(habit.id, today),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: done ? 0.92 : 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        habit.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            habit.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: <Widget>[
                              Icon(
                                streak > 0
                                    ? Icons.local_fire_department_rounded
                                    : Icons.bolt_rounded,
                                size: 15,
                                color: streak > 0
                                    ? const Color(0xFFE8890C)
                                    : scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                streak > 0
                                    ? '${dayCountLabel(streak)} streak'
                                    : 'Start your streak',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Habit options',
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                      onSelected: (String value) {
                        if (value == 'edit') {
                          onEdit();
                        } else if (value == 'delete') {
                          onDelete();
                        }
                      },
                      itemBuilder: (BuildContext context) =>
                          const <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                leading: Icon(Icons.edit_outlined),
                                title: Text('Edit'),
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                visualDensity: VisualDensity.compact,
                                leading: Icon(Icons.delete_outline),
                                title: Text('Delete'),
                              ),
                            ),
                          ],
                    ),
                    IconButton(
                      key: ValueKey<String>('toggle_${habit.id}'),
                      tooltip: done ? 'Mark as not done' : 'Mark as done',
                      onPressed: () => store.toggleHabit(habit.id, today),
                      icon: Icon(
                        done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 30,
                        color: done ? color : scheme.outline,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    for (int index = 0; index < 7; index++)
                      Expanded(
                        child: _DayPill(
                          habit: habit,
                          day: shiftDays(today, index - 6),
                          isToday: index == 6,
                          onTap: () => store.toggleHabit(
                            habit.id,
                            shiftDays(today, index - 6),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.habit,
    required this.day,
    required this.isToday,
    required this.onTap,
  });

  final Habit habit;
  final DateTime day;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool completed = habit.isCompletedOn(day);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2.5),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: completed ? habit.color : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
            border: isToday && !completed
                ? Border.all(
                    color: habit.color.withValues(alpha: 0.7),
                    width: 1.4,
                  )
                : null,
          ),
          child: Text(
            weekdayLetter(day),
            style: theme.textTheme.labelSmall?.copyWith(
              color: completed ? Colors.white : scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
