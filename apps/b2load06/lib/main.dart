import 'package:flutter/material.dart';

void main() {
  runApp(const WeatherNotesApp());
}

enum WeatherCondition {
  sunny('Sunny', Icons.wb_sunny_rounded, Color(0xFFF59E0B)),
  cloudy('Cloudy', Icons.cloud_rounded, Color(0xFF64748B)),
  rainy('Rainy', Icons.water_drop_rounded, Color(0xFF3B82F6)),
  snowy('Snowy', Icons.ac_unit_rounded, Color(0xFF0EA5E9)),
  stormy('Stormy', Icons.bolt_rounded, Color(0xFF8B5CF6));

  const WeatherCondition(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class WeatherNote {
  const WeatherNote({
    required this.id,
    required this.text,
    required this.condition,
    required this.temperature,
    required this.createdAt,
  });

  final int id;
  final String text;
  final WeatherCondition condition;
  final double? temperature;
  final DateTime createdAt;
}

class WeatherNotesApp extends StatelessWidget {
  const WeatherNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F7CFF)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F7CFF),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const NotesScreen(),
    );
  }
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _tempController = TextEditingController();
  final List<WeatherNote> _notes = <WeatherNote>[];

  WeatherCondition _condition = WeatherCondition.sunny;
  int _nextId = 1;

  @override
  void dispose() {
    _noteController.dispose();
    _tempController.dispose();
    super.dispose();
  }

  void _addNote() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String text = _noteController.text.trim();
    final double? temperature = double.tryParse(
      _tempController.text.trim().replaceAll(',', '.'),
    );

    setState(() {
      _notes.insert(
        0,
        WeatherNote(
          id: _nextId++,
          text: text,
          condition: _condition,
          temperature: temperature,
          createdAt: DateTime.now(),
        ),
      );
      _noteController.clear();
      _tempController.clear();
      _condition = WeatherCondition.sunny;
    });

    FocusScope.of(context).unfocus();
  }

  void _deleteNote(WeatherNote note) {
    setState(() {
      _notes.removeWhere((WeatherNote n) => n.id == note.id);
    });
  }

  String _formatTime(DateTime time) {
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Notes'),
        centerTitle: false,
        actions: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Chip(
              avatar: const Icon(Icons.notes_rounded, size: 16),
              label: Text('${_notes.length}'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNote,
        key: const Key('add-note-button'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add note'),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TextFormField(
                          key: const Key('note-field'),
                          controller: _noteController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'What is the weather like?',
                            hintText: 'e.g. Clear skies over the park',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.edit_note_rounded),
                          ),
                          validator: (String? value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please write a short note.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          key: const Key('temp-field'),
                          controller: _tempController,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Temperature in °C (optional)',
                            hintText: 'e.g. 21.5',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.thermostat_rounded),
                          ),
                          validator: (String? value) {
                            final String trimmed = value?.trim() ?? '';
                            if (trimmed.isEmpty ||
                                double.tryParse(trimmed.replaceAll(',', '.')) !=
                                    null) {
                              return null;
                            }
                            return 'Enter a valid number, e.g. 21.5.';
                          },
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: WeatherCondition.values
                              .map(
                                (WeatherCondition condition) => ChoiceChip(
                                  label: Text(condition.label),
                                  avatar: Icon(
                                    condition.icon,
                                    size: 18,
                                    color: condition.color,
                                  ),
                                  selected: _condition == condition,
                                  onSelected: (bool selected) {
                                    if (selected) {
                                      setState(() => _condition = condition);
                                    }
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _notes.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const <Widget>[
                          Text('🌤️', style: TextStyle(fontSize: 48)),
                          SizedBox(height: 12),
                          Text('No notes yet'),
                          SizedBox(height: 4),
                          Text('Use the form above to log the weather.'),
                        ],
                      ),
                    )
                  : ListView.separated(
                      key: const Key('notes-list'),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: _notes.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (BuildContext context, int index) {
                        final WeatherNote note = _notes[index];
                        final String temp = note.temperature == null
                            ? '—'
                            : '${note.temperature!.toStringAsFixed(
                                note.temperature!.truncateToDouble() ==
                                        note.temperature
                                    ? 0
                                    : 1,
                              )} °C';
                        return Card(
                          elevation: 0,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  note.condition.color.withValues(alpha: 0.18),
                              foregroundColor: note.condition.color,
                              child: Icon(note.condition.icon),
                            ),
                            title: Text(
                              note.text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${note.condition.label} · $temp · ${_formatTime(note.createdAt)}',
                            ),
                            trailing: IconButton(
                              tooltip: 'Delete note',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => _deleteNote(note),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
