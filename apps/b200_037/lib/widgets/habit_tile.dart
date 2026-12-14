import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.today,
    required this.accent,
    required this.onToggle,
  });

  final Habit habit;
  final DateTime today;
  final Color accent;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final completed = habit.isCompletedOn(today);
    final streak = habit.currentStreak(today);
    final recent = habit.recentCompletion(today);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: completed
          ? scheme.primaryContainer.withValues(alpha: 0.45)
          : scheme.surfaceContainerHighest.withValues(alpha: 0.55),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(habit.emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration:
                            completed ? TextDecoration.lineThrough : null,
                        color: completed
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          streak > 0
                              ? '🔥 $streak day${streak == 1 ? '' : 's'}'
                              : 'New',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: streak > 0
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 10),
                        for (var i = 0; i < recent.length; i++)
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: recent[i]
                                  ? accent
                                  : scheme.outlineVariant
                                      .withValues(alpha: 0.6),
                              border: i == recent.length - 1
                                  ? Border.all(
                                      color: scheme.onSurface
                                          .withValues(alpha: 0.35),
                                      width: 1.2,
                                    )
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: completed,
                onChanged: (_) => onToggle(),
                shape: const CircleBorder(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
