import 'package:flutter/material.dart';

void main() {
  runApp(const NotesApp());
}

class Note {
  Note({required this.title, required this.body, required this.createdAt});

  final String title;
  final String body;
  final DateTime createdAt;
}

class AddNoteResult {
  const AddNoteResult({required this.title, required this.body});

  final String title;
  final String body;
}

class NotesController extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  void add(String title, String body) {
    _notes.insert(
      0,
      Note(title: title, body: body, createdAt: DateTime.now()),
    );
    notifyListeners();
  }

  void removeAt(int index) {
    _notes.removeAt(index);
    notifyListeners();
  }
}

class NotesApp extends StatefulWidget {
  const NotesApp({super.key});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  final NotesController _controller = NotesController();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress006',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: NotesHomeScreen(controller: _controller),
    );
  }
}

class NotesHomeScreen extends StatelessWidget {
  const NotesHomeScreen({super.key, required this.controller});

  final NotesController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final List<Note> notes = controller.notes;
          if (notes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.note_alt_outlined, size: 64),
                  SizedBox(height: 12),
                  Text(
                    'No notes yet.\nTap + to add one.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (BuildContext context, int index) {
              final Note note = notes[index];
              return ListTile(
                leading: const Icon(Icons.note_alt_outlined),
                title: Text(note.title.isEmpty ? 'Untitled' : note.title),
                subtitle: Text(
                  note.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Delete note',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => controller.removeAt(index),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add note',
        onPressed: () async {
          final AddNoteResult? result =
              await Navigator.of(context).push<AddNoteResult>(
            MaterialPageRoute<AddNoteResult>(
              builder: (_) => const AddNoteScreen(),
            ),
          );
          if (result != null) {
            controller.add(result.title, result.body);
          }
        },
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
        const SnackBar(content: Text('Write something first.')),
      );
      return;
    }
    Navigator.of(context).pop(AddNoteResult(title: title, body: body));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Note'),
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
          children: <Widget>[
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: TextField(
                controller: _bodyController,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
