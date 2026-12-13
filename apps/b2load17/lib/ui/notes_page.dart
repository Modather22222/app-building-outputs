import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/password_note.dart';
import '../state/vault.dart';
import 'note_editor_sheet.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vault = VaultScope.of(context);
    final notes = vault.notes;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Password Notes'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(
                '${notes.length} saved',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        ],
      ),
      body: notes.isEmpty
          ? const _EmptyView()
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return _NoteTile(
                  note: note,
                  onEdit: () => showNoteEditor(context, existing: note),
                  onDelete: () => _delete(context, vault, note, index),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showNoteEditor(context),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
    );
  }

  void _delete(
    BuildContext context,
    Vault vault,
    PasswordNote note,
    int index,
  ) {
    final removed = vault.remove(note.id);
    if (removed == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${removed.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => vault.restore(removed, index),
          ),
        ),
      );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 64, color: theme.colorScheme.outline),
          const SizedBox(height: 12),
          Text('No notes yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "New note" to save your first credential.',
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _NoteTile extends StatefulWidget {
  const _NoteTile({
    required this.note,
    required this.onEdit,
    required this.onDelete,
  });

  final PasswordNote note;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_NoteTile> createState() => _NoteTileState();
}

class _NoteTileState extends State<_NoteTile> {
  bool _revealed = false;

  String get _initial {
    final title = widget.note.title.trim();
    return title.isEmpty ? '?' : title[0].toUpperCase();
  }

  Future<void> _copyPassword() async {
    await Clipboard.setData(ClipboardData(text: widget.note.password));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Password for "${widget.note.title}" copied')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final note = widget.note;
    final muted = theme.textTheme.bodyMedium
            ?.copyWith(color: colorScheme.onSurfaceVariant) ??
        const TextStyle();

    return Dismissible(
      key: ValueKey('dismiss-${note.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        clipBehavior: Clip.antiAlias,
        decoration:
            BoxDecoration(borderRadius: BorderRadius.circular(12), color: colorScheme.errorContainer),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
      ),
      onDismissed: (_) => widget.onDelete(),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: widget.onEdit,
          isThreeLine: true,
          leading: CircleAvatar(
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: Text(_initial),
          ),
          title: Text(
            note.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (note.username.isNotEmpty)
                  Text(
                    note.username,
                    style: muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(
                  _revealed ? note.password : '•' * note.password.length,
                  style: const TextStyle(fontFamily: 'monospace'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: _revealed ? 'Hide password' : 'Reveal password',
                icon: Icon(_revealed ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _revealed = !_revealed),
              ),
              IconButton(
                tooltip: 'Copy password',
                icon: const Icon(Icons.copy),
                onPressed: _copyPassword,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
