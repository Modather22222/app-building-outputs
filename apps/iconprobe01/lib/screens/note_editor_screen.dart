import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../utils/format.dart';
import '../widgets/press_scale.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, required this.store, this.existing});

  final NotesStore store;
  final Note? existing;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  final FocusNode _titleFocus = FocusNode();
  final FocusNode _bodyFocus = FocusNode();

  late final String _initialTitle;
  late final String _initialBody;
  bool _titleError = false;
  bool _allowPop = false;

  @override
  void initState() {
    super.initState();
    _initialTitle = widget.existing?.title ?? '';
    _initialBody = widget.existing?.body ?? '';
    _titleController = TextEditingController(text: _initialTitle);
    _bodyController = TextEditingController(text: _initialBody);
    _titleController.addListener(_onTextChanged);
    _bodyController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_onTextChanged);
    _bodyController.removeListener(_onTextChanged);
    _titleController.dispose();
    _bodyController.dispose();
    _titleFocus.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {
      if (_titleError && _titleController.text.trim().isNotEmpty) {
        _titleError = false;
      }
    });
  }

  bool get _isDirty =>
      _titleController.text != _initialTitle ||
      _bodyController.text != _initialBody;

  int get _wordCount {
    final String text = _bodyController.text.trim();
    if (text.isEmpty) {
      return 0;
    }
    return text.split(RegExp(r'\s+')).length;
  }

  void _save() {
    final String title = _titleController.text.trim();
    final String body = _bodyController.text.trim();

    if (title.isEmpty) {
      setState(() => _titleError = true);
      HapticFeedback.mediumImpact();
      _titleFocus.requestFocus();
      return;
    }

    HapticFeedback.lightImpact();

    if (widget.existing == null) {
      widget.store.addNote(title: title, body: body);
    } else if (!_isDirty) {
      Navigator.of(context).pop(false);
      return;
    } else {
      widget.store.updateNote(widget.existing!.id, title: title, body: body);
    }

    _allowPop = true;
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmDiscard() async {
    final bool? discard = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Discard this note?'),
          content: const Text('Your words have not been saved yet.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep writing'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );
    if (discard == true && mounted) {
      _allowPop = true;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool isEditing = widget.existing != null;

    return PopScope(
      canPop: _allowPop || !_isDirty,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) {
          return;
        }
        _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: Text(isEditing ? 'Edit note' : 'New note'),
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextField(
                  controller: _titleController,
                  focusNode: _titleFocus,
                  autofocus: !isEditing,
                  maxLines: 3,
                  minLines: 1,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _bodyFocus.requestFocus(),
                  style: theme.textTheme.headlineSmall,
                  decoration: InputDecoration(
                    hintText: 'Title',
                    hintStyle: theme.textTheme.headlineSmall?.copyWith(
                      color: scheme.onSurface.withValues(alpha: 0.32),
                    ),
                    errorText: _titleError ? 'Add a title first' : null,
                    errorStyle: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.error,
                    ),
                    isCollapsed: true,
                  ),
                ),
                const SizedBox(height: 16),
                Divider(color: scheme.outlineVariant),
                const SizedBox(height: 16),
                Expanded(
                  child: TextField(
                    controller: _bodyController,
                    focusNode: _bodyFocus,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                    decoration: InputDecoration(
                      hintText: 'Start writing...',
                      hintStyle: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.32),
                      ),
                      isCollapsed: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            border: Border(
              top: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.8),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          formatWordCount(_wordCount),
                          style: theme.textTheme.labelMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isEditing
                              ? 'Last edited ${formatRelativeDate(widget.existing!.updatedAt).toLowerCase()}'
                              : 'Kept on this device',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  PressScale(
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: Text(
                        isEditing ? 'Save changes' : 'Save note',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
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
