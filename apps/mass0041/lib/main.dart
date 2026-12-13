import 'package:flutter/material.dart';

void main() => runApp(const NotesApp());

/// A single note with a title and optional body text.
class Note {
  const Note(this.title, this.body);

  final String title;
  final String body;
}

/// In-memory store of notes for the current session.
class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  void add(Note note) {
    _notes.insert(0, note);
    notifyListeners();
  }

  void remove(Note note) {
    _notes.remove(note);
    notifyListeners();
  }
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0041',
      theme: ThemeData(useMaterial3: true),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  final NotesStore _store = NotesStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _openAddNote() async {
    final Note? note = await Navigator.of(context).push(
      MaterialPageRoute<Note>(builder: (_) => const AddNoteScreen()),
    );
    if (note != null) {
      _store.add(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mass mass0041')),
      body: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (_store.notes.isEmpty) {
            return const Center(
              child: Text(
                'No notes yet.\nTap + to add one.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            itemCount: _store.notes.length,
            itemBuilder: (context, index) {
              final Note note = _store.notes[index];
              return Dismissible(
                key: ObjectKey(note),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => _store.remove(note),
                background: Container(
                  color: Theme.of(context).colorScheme.errorContainer,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: Icon(
                    Icons.delete,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
                child: ListTile(
                  title: Text(
                    note.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: note.body.isEmpty
                      ? null
                      : Text(
                          note.body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddNote,
        tooltip: 'Add note',
        child: const Icon(Icons.add),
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

  bool get _canSave =>
      _titleController.text.trim().isNotEmpty ||
      _bodyController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    final String title = _titleController.text.trim();
    final String body = _bodyController.text.trim();
    if (title.isEmpty && body.isEmpty) return;
    final String effectiveTitle =
        title.isEmpty ? body.split('\n').first : title;
    Navigator.of(context).pop(Note(effectiveTitle, body));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New note'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Save note',
            onPressed: _canSave ? _save : null,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _bodyController,
                expands: true,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
