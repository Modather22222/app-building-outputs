import 'package:flutter/material.dart';

import '../models/note.dart';
import '../utils/format.dart';
import 'press_scale.dart';

enum NoteCardAction { pin, delete }

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onOpen,
    required this.onAction,
  });

  final Note note;
  final VoidCallback onOpen;
  final ValueChanged<NoteCardAction> onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    final Widget card = PressScale(
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.75),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 4,
                  height: 44,
                  decoration: BoxDecoration(
                    color: note.pinned ? scheme.secondary : scheme.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (note.hasBody) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          note.preview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Text(
                            formatRelativeDate(note.updatedAt),
                            style: theme.textTheme.labelMedium,
                          ),
                          if (note.pinned) ...<Widget>[
                            const SizedBox(width: 10),
                            Icon(
                              Icons.push_pin_rounded,
                              size: 13,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Pinned',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.secondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<NoteCardAction>(
                  tooltip: 'Note options',
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: scheme.onSurface.withValues(alpha: 0.55),
                  ),
                  onSelected: onAction,
                  itemBuilder: (BuildContext context) =>
                      <PopupMenuEntry<NoteCardAction>>[
                    PopupMenuItem<NoteCardAction>(
                      value: NoteCardAction.pin,
                      child: Row(
                        children: <Widget>[
                          Icon(
                            note.pinned
                                ? Icons.push_pin_outlined
                                : Icons.push_pin_rounded,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(note.pinned ? 'Unpin note' : 'Pin note'),
                        ],
                      ),
                    ),
                    PopupMenuItem<NoteCardAction>(
                      value: NoteCardAction.delete,
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.delete_outline_rounded, size: 20),
                          const SizedBox(width: 12),
                          const Text('Delete note'),
                        ],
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

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>(note.id),
      tween: Tween<double>(begin: 0, end: 1),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: card,
    );
  }
}
