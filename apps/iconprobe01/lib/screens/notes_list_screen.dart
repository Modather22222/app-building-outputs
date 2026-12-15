import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../ui/smooth_route.dart';
import '../utils/format.dart';
import '../widgets/note_card.dart';
import '../widgets/press_scale.dart';
import 'note_editor_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key, required this.store});

  final NotesStore store;

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _searching = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocus.requestFocus();
      }
    });
  }

  void _closeSearch() {
    _searchController.clear();
    widget.store.setQuery('');
    _searchFocus.unfocus();
    setState(() => _searching = false);
  }

  Future<void> _openEditor([Note? note]) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      smoothPageRoute(
        context,
        NoteEditorScreen(store: widget.store, existing: note),
      ),
    );
    if (!mounted || saved != true) {
      return;
    }
  }

  void _handleCardAction(Note note, NoteCardAction action) {
    switch (action) {
      case NoteCardAction.pin:
        HapticFeedback.selectionClick();
        widget.store.togglePin(note.id);
      case NoteCardAction.delete:
        _deleteNote(note);
    }
  }

  void _deleteNote(Note note) {
    HapticFeedback.mediumImpact();
    widget.store.deleteNote(note.id);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Note deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => widget.store.restoreNote(note),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (BuildContext context, Widget? child) {
            final List<Note> notes = widget.store.visibleNotes;
            final List<Note> pinned =
                notes.where((Note note) => note.pinned).toList();
            final List<Note> others =
                notes.where((Note note) => !note.pinned).toList();

            return CustomScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: <Widget>[
                if (_searching)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: _SearchBar(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        onChanged: widget.store.setQuery,
                        onClose: _closeSearch,
                        onClear: () {
                          _searchController.clear();
                          widget.store.setQuery('');
                          _searchFocus.requestFocus();
                        },
                      ),
                    ),
                  )
                else
                  SliverToBoxAdapter(
                    child: _Header(
                      noteCount: widget.store.totalCount,
                      pinnedCount: widget.store.pinnedCount,
                      onSearch: _openSearch,
                    ),
                  ),
                if (_searching)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Text(
                        notes.isEmpty
                            ? 'No matches'
                            : '${notes.length} ${notes.length == 1 ? 'match' : 'matches'}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                  )
                else
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                if (notes.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      isSearch: _searching || !widget.store.isEmpty,
                      onClearSearch: _closeSearch,
                    ),
                  )
                else ...<Widget>[
                  if (pinned.isNotEmpty) ...<Widget>[
                    const SliverToBoxAdapter(child: _SectionLabel('Pinned')),
                    _noteSliver(pinned),
                  ],
                  if (pinned.isNotEmpty && others.isNotEmpty)
                    const SliverToBoxAdapter(child: _SectionLabel('Notes')),
                  if (others.isNotEmpty) _noteSliver(others),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: _searching
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: PressScale(
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openEditor(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Icons.edit_rounded, size: 20),
                      label: const Text('New note'),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _noteSliver(List<Note> notes) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            final Note note = notes[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NoteCard(
                note: note,
                onOpen: () => _openEditor(note),
                onAction: (NoteCardAction action) =>
                    _handleCardAction(note, action),
              ),
            );
          },
          childCount: notes.length,
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.noteCount,
    required this.pinnedCount,
    required this.onSearch,
  });

  final int noteCount;
  final int pinnedCount;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    final String summary;
    if (noteCount == 0) {
      summary = 'A quiet place for what matters.';
    } else if (pinnedCount > 0) {
      summary = '$noteCount ${noteCount == 1 ? 'note' : 'notes'} kept, '
          '$pinnedCount pinned';
    } else {
      summary = '$noteCount ${noteCount == 1 ? 'note' : 'notes'} kept';
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  formatLongDate(DateTime.now()).toUpperCase(),
                  style: theme.textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Text('Your notes', style: theme.textTheme.displaySmall),
                const SizedBox(height: 6),
                Text(summary, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Search notes',
            onPressed: onSearch,
            icon: Icon(
              Icons.search_rounded,
              color: scheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClose,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Row(
      children: <Widget>[
        IconButton(
          tooltip: 'Close search',
          onPressed: onClose,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.8),
              ),
            ),
            padding: const EdgeInsets.only(left: 14, right: 4),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: scheme.onSurface.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: true,
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(
                      hintText: 'Search notes',
                      hintStyle: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.45),
                      ),
                      isCollapsed: true,
                    ),
                  ),
                ),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (BuildContext context, TextEditingValue value, _) {
                    if (value.text.isEmpty) {
                      return const SizedBox(width: 8);
                    }
                    return IconButton(
                      tooltip: 'Clear search',
                      onPressed: onClear,
                      icon: const Icon(Icons.close_rounded, size: 20),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isSearch, required this.onClearSearch});

  final bool isSearch;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: scheme.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.8),
              ),
            ),
            child: Icon(
              isSearch ? Icons.search_off_rounded : Icons.auto_stories_rounded,
              size: 34,
              color: scheme.secondary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isSearch ? 'No matches' : 'A clean page',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            isSearch
                ? 'Nothing here for that search yet. Try another word or clear it.'
                : 'Tap New note and keep a thought, a list, or a line worth remembering.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          if (isSearch) ...<Widget>[
            const SizedBox(height: 16),
            TextButton(
              onPressed: onClearSearch,
              child: const Text('Clear search'),
            ),
          ],
        ],
      ),
    );
  }
}
