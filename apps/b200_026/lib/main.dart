import 'package:flutter/material.dart';

void main() => runApp(const NotesApp());

class Note {
  Note({required this.id, required this.title, required this.body});

  final int id;
  String title;
  String body;
}

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void add(String title, String body) {
    _notes.insert(
      0,
      Note(
        id: _nextId++,
        title: title.trim().isEmpty ? 'Untitled' : title.trim(),
        body: body.trim(),
      ),
    );
    notifyListeners();
  }

  void remove(int id) {
    _notes.removeWhere((Note n) => n.id == id);
    notifyListeners();
  }
}

class NotesApp extends StatefulWidget {
  const NotesApp({super.key});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  final NotesStore _store = NotesStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotesScope(
      store: _store,
      child: MaterialApp(
        title: 'Notes',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
        ),
        home: const NotesListScreen(),
      ),
    );
  }
}

class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({
    super.key,
    required NotesStore store,
    required super.child,
  }) : super(notifier: store);

  static NotesStore of(BuildContext context) {
    final NotesScope? scope =
        context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'NotesScope not found in context');
    return scope!.notifier!;
  }
}

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NotesStore store = NotesScope.of(context);
    final List<Note> notes = store.notes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
      ),
      body: notes.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.sticky_note_2_outlined, size: 64),
                    SizedBox(height: 12),
                    Text('No notes yet'),
                    SizedBox(height: 4),
                    Text('Tap + to add your first note.'),
                  ],
                ),
              ),
            )
          : ListView.separated(
              itemCount: notes.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (BuildContext context, int index) {
                final Note note = notes[index];
                return Dismissible(
                  key: ValueKey<int>(note.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    color: Theme.of(context).colorScheme.error,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    store.remove(note.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Deleted "${note.title}"')),
                    );
                  },
                  child: ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: note.body.isEmpty
                        ? null
                        : Text(
                            note.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: IconButton(
                      tooltip: 'Delete',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        store.remove(note.id);
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AddNoteScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add note'),
      ),
    );
  }
}

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    final String title = _titleController.text.trim();
    final String body = _bodyController.text.trim();
    if (title.isEmpty && body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a title or some text first.')),
      );
      return;
    }
    NotesScope.of(context).add(title, body);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add note'),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _bodyController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _save,
        tooltip: 'Save note',
        child: const Icon(Icons.check),
      ),
    );
  }
}
